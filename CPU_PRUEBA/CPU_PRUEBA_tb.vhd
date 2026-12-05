-------------------------------------------------------------------------------
--
-- Company : Universidad Miguel Hernandez
-- Engineer: javie
-- 
-- Create Date:    16/11/2026 11:40:51
-- Project Name:   ALU
-- Module Name:    ALU.vhd
-- Description:
--
-- Additional Comments:
--
-------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity CPU_PRUEBA_tb is
end CPU_PRUEBA_tb;

architecture prueba of CPU_PRUEBA_tb is
    subtype palabra_t is std_logic_vector(9 downto 0);
    subtype dato_t is std_logic_vector(10 downto 0);
    signal clk : std_logic := '0';
    signal reset : std_logic := '1';
    signal ldpc, cntpc, ldir, ldmar, rw : std_logic := '0';
    signal ldr1, ldr2, ldr3, ldmbr, ldflags : std_logic := '0';
    signal selmbr, selma, selmb : std_logic_vector(1 downto 0) := "00";
    signal oper : std_logic_vector(3 downto 0) := "0000";
    signal direccion_pc, palabra_memp, encabezado : palabra_t;
    signal rf : std_logic_vector(1 downto 0);
    signal operando, direccion_mar, dato_memd, entrada_mbr : dato_t;
    signal r1, r2, r3, mbr, a, b, resultado : dato_t;
    signal comparacion, flags : std_logic_vector(1 downto 0);
    signal es_negativo, error_div : std_logic;
begin
    contador: entity work.PC(rtl)
        port map (clk => clk, reset => reset, ldpc => ldpc, cntpc => cntpc,
                  dato_in => palabra_memp, direccion => direccion_pc);
    programa: entity work.MEM_P(rtl)
        port map (direccion => direccion_pc, palabra => palabra_memp);
    instruccion: entity work.IR(rtl)
        port map (clk => clk, reset => reset, ldir => ldir, palabra => palabra_memp,
                  encabezado => encabezado, coop => open, m => open, rd => open, rf => rf);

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
                       resultado when "10", (others => '0') when others;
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

    pasos_manuales: process
        procedure pulso is
        begin
            wait for 5 ns;
            clk <= '1';
            wait for 10 ns;
            clk <= '0';
            wait for 5 ns;
            cntpc <= '0';
            ldpc <= '0';
            ldir <= '0';
            ldmar <= '0';
            rw <= '0';
            ldmbr <= '0';
            ldr1 <= '0';
            ldr2 <= '0';
            ldr3 <= '0';
            ldflags <= '0';
        end procedure;
    begin
        wait for 5 ns;
        reset <= '0';

        ldir <= '1'; cntpc <= '1'; pulso;
        selmbr <= "01"; ldmbr <= '1'; cntpc <= '1'; pulso;
        selma <= "11"; oper <= "0000"; ldr1 <= '1'; pulso;
        ldir <= '1'; cntpc <= '1'; pulso;
        selmbr <= "01"; ldmbr <= '1'; cntpc <= '1'; pulso;
        selma <= "11"; oper <= "0000"; ldr2 <= '1'; pulso;
		ldir <= '1'; cntpc <= '1'; pulso;
		selmbr <= "01"; ldmbr <= '1'; cntpc <= '1'; pulso;
		selma <= "11"; oper <= "0000"; ldr3 <= '1'; pulso;
		ldir <= '1'; cntpc <= '1'; pulso;
		ldmar <= '1'; cntpc <= '1'; pulso;
		selmbr <= "00"; ldmbr <= '1'; pulso;
		selma <= "11"; selmb <= "10"; oper <= "0011"; ldr3 <= '1'; pulso; 

        wait;
    end process;
end prueba;


