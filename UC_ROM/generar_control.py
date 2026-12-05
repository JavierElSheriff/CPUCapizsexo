"""Genera UC_ROM.vhd desde las filas con microinstrucciones en Sheet1."""
from pathlib import Path
from itertools import groupby
from tempfile import NamedTemporaryFile
import re
import sys
from xml.etree import ElementTree
from zipfile import ZipFile


NS = {"x": "http://schemas.openxmlformats.org/spreadsheetml/2006/main"}
ADDRESS_FIELDS = {"D": 4, "E": 2, "F": 2, "G": 2, "H": 3}
# Orden de mayor a menor peso, igual al de la formula HEX UC.
CONTROL_FIELDS = {
    "I": 1, "J": 1, "K": 1, "L": 1, "M": 1, "N": 1, "O": 2, "P": 1,
    "Q": 1, "R": 1, "S": 1, "T": 2, "U": 2, "V": 4,
    "Z": 2, "AA": 1, "AB": 1, "W": 2,
}
CONTROL_BITS = sum(CONTROL_FIELDS.values())
HEX_DIGITS = (CONTROL_BITS + 3) // 4


def read_words(path):
    with ZipFile(path) as workbook:
        strings = []
        if "xl/sharedStrings.xml" in workbook.namelist():
            strings = [
                "".join(t.text or "" for t in entry.findall(".//x:t", NS))
                for entry in ElementTree.fromstring(workbook.read("xl/sharedStrings.xml"))
            ]
        sheet = ElementTree.fromstring(workbook.read("xl/worksheets/sheet1.xml"))
        cells = {}
        for cell in sheet.findall("x:sheetData/x:row/x:c", NS):
            value = cell.findtext("x:v", namespaces=NS)
            if cell.get("t") == "s":
                value = strings[int(value)]
            elif cell.get("t") == "inlineStr":
                value = "".join(t.text or "" for t in cell.findall(".//x:t", NS))
            cells[cell.get("r")] = value

    words = {}
    header = "COOP M RD RF CNT RW LDMAR LDPC CNTPC RST LDIR SELMBR LDMBR LDR1 LDR2 LDR3 SLMA SELMB OPER".split()
    headers = dict(zip((*ADDRESS_FIELDS, *CONTROL_FIELDS), header))
    headers.update({"Z": "COND FLAGS", "AA": "LDOUT", "AB": "HALT", "W": "FLAGS", "Y": "HEX UC"})
    for column, label in headers.items():
        actual = (cells.get(column + "1") or "").strip().upper()
        if actual != label:
            raise ValueError(f"Se esperaba {label} en {column}1")

    def bits_for(row, fields):
        parts = []
        for column, width in fields.items():
            address = f"{column}{row}"
            raw = (cells.get(address) or "").strip()
            if not 1 <= len(raw) <= width or not re.fullmatch(r"[01]+", raw):
                raise ValueError(f"{address} debe contener {width} bits: {raw!r}")
            parts.append(raw.zfill(width))
        return "".join(parts)

    used = sorted(int(addr[1:]) for addr, value in cells.items()
                  if re.fullmatch(r"D[0-9]+", addr) and addr != "D1" and value)
    for row in used:
        microaddress = int(bits_for(row, ADDRESS_FIELDS), 2)
        hex_uc = (cells.get(f"Y{row}") or "").strip().upper()
        match = re.fullmatch(rf'X"([0-9A-F]{{{HEX_DIGITS}}})"', hex_uc)
        if not match:
            raise ValueError(f'Falta un literal HEX de {HEX_DIGITS} digitos en Y{row}. Recalcula y guarda el Excel.')
        word = int(match[1], 16)
        if word != int(bits_for(row, CONTROL_FIELDS), 2):
            raise ValueError(f"Y{row} no coincide con sus senales de control. Recalcula y guarda el Excel.")
        if microaddress in words and words[microaddress] != word:
            raise ValueError(f"Fila {row}: dos controles distintos en la misma microdireccion")
        words[microaddress] = word
    if not words:
        raise ValueError("La tabla no contiene microinstrucciones")
    return words


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("Uso: python generar_control.py ruta_al_excel.xlsx")
    words = read_words(sys.argv[1])
    last = max(words)
    rows = []
    for start in range(0, last + 1, 8):
        literals = [f'x"{words.get(address, 0):0{HEX_DIGITS}X}"'
                    for address in range(start, min(start + 8, last + 1))]
        rows.append("        " + ", ".join(literals))
    if last < 8191:
        rows.append(f'        others => x"{0:0{HEX_DIGITS}X}"')
    contents = ",\n".join(rows)
    ranges = []
    for _, group in groupby(enumerate(sorted(words)), key=lambda pair: pair[1] - pair[0]):
        addresses = [addr for _, addr in group]
        ranges.append(f"{addresses[0]} to {addresses[-1]}")
    available = " | ".join(ranges)
    rtl = f"""library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Generada desde el Excel. Direccion = encabezado del IR & CNT.
entity UC_ROM is
    port (direccion : in std_logic_vector(12 downto 0);
          palabra : out std_logic_vector({CONTROL_BITS - 1} downto 0);
          disponible : out std_logic);
end UC_ROM;

architecture rtl of UC_ROM is
    -- El literal HEX tiene {HEX_DIGITS * 4} bits. Los {HEX_DIGITS * 4 - CONTROL_BITS} altos son relleno.
    type tabla_t is array (0 to 8191) of std_logic_vector({HEX_DIGITS * 4 - 1} downto 0);
    constant contenido : tabla_t := (
{contents}
    );
begin
    process(direccion)
    begin
        palabra <= (others => '0');
        disponible <= '0';
        if not is_x(direccion) then
            palabra <= contenido(to_integer(unsigned(direccion)))({CONTROL_BITS - 1} downto 0);
            case to_integer(unsigned(direccion)) is
                when {available} => disponible <= '1';
                when others => null;
            end case;
        end if;
    end process;
end rtl;
"""
    dest = Path(__file__).with_name("UC_ROM.vhd")
    with NamedTemporaryFile(dir=dest.parent, delete=False, mode="w", encoding="ascii") as tmp:
        tmp.write(rtl)
    Path(tmp.name).replace(dest)
    print(f"{dest.name}: {len(words)} microinstrucciones exportadas.")
