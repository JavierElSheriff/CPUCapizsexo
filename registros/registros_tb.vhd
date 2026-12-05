-------------------------------------------------------------------------------
--
-- Company : Universidad Miguel Hernandez
-- Engineer: javie
-- 
-- Create Date:    16/11/2026 11:40:16
-- Project Name:   registros
-- Module Name:    registros_tb.vhd
-- Description:
--
-- Additional Comments:
--
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity registros_tb is end;

architecture prueba of registros_tb is
    subtype dato_t is std_logic_vector(10 downto 0);
    constant CERO : dato_t := (others => '0');
    constant DATO_MBR_PRUEBA : dato_t := std_logic_vector(to_unsigned(16#405#, 11));
    signal clk : std_logic := '0';
    signal fin : boolean := false;
    signal reset : std_logic := '1';
    signal ldr1, ldr2, ldr3, ldmbr : std_logic := '0';
    signal dato_alu : dato_t := CERO;
    signal r1, r2, r3, mbr : dato_t;
begin
    clk <= not clk after 10 ns when not fin else '0';

    dut: entity work.registros(rtl)
        port map (clk => clk, reset => reset,
                  ldr1 => ldr1, ldr2 => ldr2, ldr3 => ldr3, ldmbr => ldmbr,
                  dato_alu => dato_alu, dato_mbr => DATO_MBR_PRUEBA,
                  r1 => r1, r2 => r2, r3 => r3, mbr => mbr);

    estimulos: process
        procedure flanco is
        begin
            wait until rising_edge(clk);
            wait for 1 ns;
        end procedure;
    begin
        wait for 2 ns;
        assert r1 = CERO and r2 = CERO and r3 = CERO and mbr = CERO
            report "Valores de reset incorrectos" severity failure;
        reset <= '0';
        dato_alu <= std_logic_vector(to_unsigned(16#013#, 11));
        ldr1 <= '1';
        ldmbr <= '1';
        flanco;
        assert unsigned(r1) = 16#013# and r2 = CERO and r3 = CERO and mbr = DATO_MBR_PRUEBA
            report "Carga de R1 o MBR incorrecta" severity failure;

        ldr1 <= '0';
        ldmbr <= '0';
        ldr2 <= '1';
        dato_alu <= std_logic_vector(to_unsigned(16#022#, 11));
        flanco;
        assert unsigned(r1) = 16#013# and unsigned(r2) = 16#022# and r3 = CERO
            report "R2 no cargo o se altero otro registro" severity failure;

        ldr2 <= '0';
        ldr3 <= '1';
        dato_alu <= std_logic_vector(to_unsigned(16#035#, 11));
        flanco;
        ldr3 <= '0';
        dato_alu <= CERO;
        flanco;
        assert unsigned(r1) = 16#013# and unsigned(r2) = 16#022#
               and unsigned(r3) = 16#035# and mbr = DATO_MBR_PRUEBA
            report "Fallo la carga de R3 o la retencion" severity failure;

        report "registros: carga independiente y retencion correctas" severity note;
        fin <= true;
        wait;
    end process;
end prueba;