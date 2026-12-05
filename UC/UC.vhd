library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity UC is
    port (
        clk, reset   : in std_logic;
        encabezado   : in std_logic_vector(9 downto 0);
        flags        : in std_logic_vector(1 downto 0);
        paso         : out unsigned(2 downto 0);
        palabra_uc   : out std_logic_vector(25 downto 0);
        rw, ldmar, ldpc, cntpc, ldir, ldmbr : out std_logic;
        ldr1, ldr2, ldr3, ldout, ldflags    : out std_logic;
        selmbr, selma, selmb               : out std_logic_vector(1 downto 0);
        oper                               : out std_logic_vector(3 downto 0);
        entrada_lista                      : in std_logic := '1';
        entrada_leida                      : out std_logic
    );
end UC;

architecture rtl of UC is
    signal cnt : unsigned(2 downto 0) := "000";
    signal detenida : std_logic := '0';
    signal direccion : std_logic_vector(12 downto 0);
    signal salida_rom, control : std_logic_vector(25 downto 0);
    signal disponible : std_logic;
    signal condicion_salto : std_logic_vector(1 downto 0);
    signal esperando_entrada : std_logic;
begin
    -- El encabezado identifica la instruccion y CNT selecciona uno de sus ocho pasos.
    direccion <= encabezado & std_logic_vector(cnt);
    memoria_control: entity work.UC_ROM(rtl)
        port map (direccion => direccion, palabra => salida_rom, disponible => disponible);

    paso <= cnt;
    -- IN selecciona la entrada externa (SELMBR = 11) y solicita cargar el MBR.
    esperando_entrada <= '1' when salida_rom(19 downto 18) = "11" and
                                   salida_rom(17) = '1' and entrada_lista /= '1' else '0';
    control <= (others => '0') when reset = '1' or detenida = '1' or esperando_entrada = '1'
               else salida_rom;
    palabra_uc <= control;
    -- El puerto puede retirar el dato en el mismo flanco en que el MBR lo carga.
    entrada_leida <= '1' when control(19 downto 18) = "11" and control(17) = '1' else '0';

    -- Las posiciones corresponden a la palabra HEX UC de Excel.
    rw <= control(25);
    ldmar <= control(24);
    condicion_salto <= control(5 downto 4);
    ldpc <= control(23) when condicion_salto = "00" or condicion_salto = flags else '0';
    cntpc <= control(22);
    ldir <= control(20);
    selmbr <= control(19 downto 18);
    ldmbr <= control(17);
    ldr1 <= control(16);
    ldr2 <= control(15);
    ldr3 <= control(14);
    selma <= control(13 downto 12);
    selmb <= control(11 downto 10);
    oper <= control(9 downto 6);
    ldout <= control(3);
    ldflags <= '1' when control(1 downto 0) = "11" else '0';

    process(clk, reset)
    begin
        if reset = '1' then
            cnt <= "000";
            detenida <= '0';
        elsif rising_edge(clk) then
            if detenida = '0' then
                -- synthesis translate_off
                assert disponible = '1' report "Falta esta microdireccion en el Excel" severity failure;
                assert salida_rom(21) = '0' report "Falta conectar RST de la tabla para esta instruccion" severity failure;
                -- synthesis translate_on
                if control(2) = '1' then
                    detenida <= '1';
                elsif esperando_entrada = '0' then
                    cnt <= cnt + 1;
                end if;
            end if;
        end if;
    end process;
end rtl;
