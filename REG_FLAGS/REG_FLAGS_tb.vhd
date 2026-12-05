-------------------------------------------------------------------------------
--
-- Company : Universidad Miguel Hernandez
-- Engineer: javie
-- 
-- Create Date:    27/11/2026 22:49:03
-- Project Name:   REG_FLAGS
-- Module Name:    REG_FLAGS_tb.vhd
-- Description:
--
-- Additional Comments:
--
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity REG_FLAGS_tb is end;
architecture prueba of REG_FLAGS_tb is
    signal clk, reset, ldflags : std_logic := '0';
    signal comparacion, flags : std_logic_vector(1 downto 0);
begin
    dut: entity work.REG_FLAGS(rtl) port map (clk, reset, ldflags, comparacion, flags);
    process
        procedure comprobar(esperado : std_logic_vector(1 downto 0)) is
        begin
            wait for 5 ns;
            assert flags = esperado report "Valor incorrecto en REG_FLAGS" severity failure;
        end procedure;
    begin
        reset <= '1'; comprobar("00");
        reset <= '0'; ldflags <= '1'; comparacion <= "01"; comprobar("00");
        clk <= '1'; comprobar("01");
        comparacion <= "10"; clk <= '0'; comprobar("01");
        ldflags <= '0'; clk <= '1'; comprobar("01");
        clk <= '0'; comprobar("01");
        ldflags <= '1'; clk <= '1'; comprobar("10");
        reset <= '1'; comprobar("00");
        report "REG_FLAGS correcto" severity note;
        wait;
    end process;
end prueba;
