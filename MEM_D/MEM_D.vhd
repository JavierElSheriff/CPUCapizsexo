-------------------------------------------------------------------------------
--
-- Company : Universidad Miguel Hernandez
-- Engineer: javie
-- 
-- Create Date:    27/11/2026 22:50:35
-- Project Name:   MEM_D
-- Module Name:    MEM_D.vhd
-- Description:
--
-- Additional Comments:
--
-------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity MEM_D is
    generic (ANCHO_DIR : positive := 10);
    port (
        clk, rw   : in  std_logic;
        direccion : in  std_logic_vector(ANCHO_DIR-1 downto 0);
        dato_in   : in  std_logic_vector(10 downto 0);
        dato_out  : out std_logic_vector(10 downto 0)
    );
end MEM_D;

architecture rtl of MEM_D is
    subtype indice_t is natural range 0 to 2**ANCHO_DIR-1;
    type memoria_t is array (indice_t) of std_logic_vector(10 downto 0);
    type lista_hex_t is array (natural range <>) of std_logic_vector(11 downto 0);
    constant datos_iniciales : lista_hex_t := (
        x"020", x"022", x"01F", x"005", x"09F", x"067"
    );

    function inicializar(datos : lista_hex_t) return memoria_t is
        variable celdas : memoria_t := (others => (others => '0'));
    begin
        for i in datos'range loop
            exit when i > celdas'high;
            celdas(i) := datos(i)(10 downto 0);
        end loop;
        return celdas;
    end function;

    signal memoria : memoria_t := inicializar(datos_iniciales);
begin
    dato_out <= (others => 'X') when is_x(direccion) else
                memoria(to_integer(unsigned(direccion)));

    process(clk)
    begin
        if rising_edge(clk) then
            if rw = '1' and not is_x(direccion) then
                memoria(to_integer(unsigned(direccion))) <= dato_in;
            end if;
        end if;
    end process;
end rtl;
