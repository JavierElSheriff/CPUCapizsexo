library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- CPU gobernada por la direccion de control IR & CNT.
entity CPU_UC is
    port (clk, reset : in std_logic;
          pc, ir : out std_logic_vector(9 downto 0);
          paso : out unsigned(2 downto 0);
          palabra_uc : out std_logic_vector(25 downto 0);
          valor_r1, valor_r2, valor_r3, valor_mbr, salida_memd : out std_logic_vector(10 downto 0);
          entrada_puerto : in std_logic_vector(10 downto 0) := (others => '0');
          salida_puerto : out std_logic_vector(10 downto 0);
          entrada_lista : in std_logic := '1';
          entrada_leida : out std_logic);
end CPU_UC;

architecture rtl of CPU_UC is
    subtype palabra_t is std_logic_vector(9 downto 0);
    subtype dato_t is std_logic_vector(10 downto 0);
    signal ldpc, cntpc, ldir, ldmar, rw : std_logic := '0';
    signal ldr1, ldr2, ldr3, ldmbr, ldflags, ldout : std_logic := '0';
    signal selmbr, selma, selmb : std_logic_vector(1 downto 0) := "00";
    signal oper : std_logic_vector(3 downto 0) := "0000";
    signal direccion_pc, palabra_memp, encabezado : palabra_t;
    signal rf : std_logic_vector(1 downto 0);
    signal operando, direccion_mar, dato_memd, entrada_mbr : dato_t;
    signal r1, r2, r3, mbr, a, b, resultado : dato_t;
    signal comparacion, flags : std_logic_vector(1 downto 0);
    signal es_negativo, error_div : std_logic;
begin
    pc <= direccion_pc;
    ir <= encabezado;
    valor_r1 <= r1;
    valor_r2 <= r2;
    valor_r3 <= r3;
    valor_mbr <= mbr;
    salida_memd <= dato_memd;
    unidad_control: entity work.UC(rtl)
        port map (
            clk => clk, reset => reset, encabezado => encabezado, flags => flags,
            paso => paso, palabra_uc => palabra_uc,
            rw => rw, ldmar => ldmar, ldpc => ldpc, cntpc => cntpc, ldir => ldir,
            ldmbr => ldmbr, ldr1 => ldr1, ldr2 => ldr2, ldr3 => ldr3,
            ldout => ldout, ldflags => ldflags, selmbr => selmbr,
            selma => selma, selmb => selmb, oper => oper,
            entrada_lista => entrada_lista, entrada_leida => entrada_leida
        );

    process(clk, reset)
    begin
        if reset = '1' then
            salida_puerto <= (others => '0');
        elsif rising_edge(clk) then
            if ldout = '1' then
                salida_puerto <= mbr;
            end if;
        end if;
    end process;
    -- El mismo cable direccion_pc sale del PC y entra en MEM_P.
    contador: entity work.PC(rtl)
        port map (clk => clk, reset => reset, ldpc => ldpc, cntpc => cntpc,
                  dato_in => palabra_memp, direccion => direccion_pc);
    programa: entity work.MEM_P(rtl)
        port map (direccion => direccion_pc, palabra => palabra_memp);
    instruccion: entity work.IR(rtl)
        port map (clk => clk, reset => reset, ldir => ldir, palabra => palabra_memp,
                  encabezado => encabezado, coop => open, m => open, rd => open, rf => rf);

    -- El bit alto del operando viene del encabezado guardado en IR.
    operando <= rf(0) & palabra_memp;
    registro_direccion: entity work.MAR(rtl)
        generic map (ANCHO_DIR => 11)
        port map (clk => clk, reset => reset, ldmar => ldmar,
                  dato_in => operando, direccion => direccion_mar);
    datos: entity work.MEM_D(rtl)
        generic map (ANCHO_DIR => 11)
        port map (clk => clk, rw => rw, direccion => direccion_mar,
                  dato_in => mbr, dato_out => dato_memd);

    with selmbr select
        entrada_mbr <= dato_memd when "00", operando when "01",
                       resultado when "10", entrada_puerto when "11",
                       (others => 'X') when others;
    banco: entity work.registros(rtl)
        port map (clk => clk, reset => reset, ldr1 => ldr1, ldr2 => ldr2,
                  ldr3 => ldr3, ldmbr => ldmbr, dato_alu => resultado,
                  dato_mbr => entrada_mbr, r1 => r1, r2 => r2, r3 => r3, mbr => mbr);
    with selma select
        a <= r1 when "00", r2 when "01", r3 when "10", mbr when "11",
             (others => 'X') when others;
    with selmb select
        b <= r1 when "00", r2 when "01", r3 when "10", mbr when "11",
             (others => 'X') when others;
    calculadora: entity work.ALU(rtl)
        port map (a => a, b => b, operacion => oper, resultado => resultado,
                  es_negativo => es_negativo, error_div => error_div, comparacion => comparacion);
    banderas: entity work.REG_FLAGS(rtl)
        port map (clk => clk, reset => reset, ldflags => ldflags,
                  comparacion => comparacion, flags => flags);

end rtl;
