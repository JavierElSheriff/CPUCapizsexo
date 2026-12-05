-------------------------------------------------------------------------------
--
-- Company : Universidad Miguel Hernandez
-- Engineer: javie
-- 
-- Create Date:    27/11/2026 22:46:15
-- Project Name:   IR
-- Module Name:    IR_tb.vhd
-- Description:
--
-- Additional Comments:
--
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity IR_tb is
end IR_tb;

architecture prueba of IR_tb is
    signal clk : std_logic := '0';
    signal fin : boolean := false;
    signal reset : std_logic := '1';
    signal ldir  : std_logic := '0';
    signal palabra, encabezado : std_logic_vector(9 downto 0);
    signal coop : std_logic_vector(3 downto 0);
    signal m, rd, rf : std_logic_vector(1 downto 0);
begin
    clk <= not clk after 10 ns when not fin else '0';

    dut: entity work.IR(rtl)
        port map (clk => clk, reset => reset, ldir => ldir, palabra => palabra,
                  encabezado => encabezado, coop => coop, m => m, rd => rd, rf => rf);

    estimulos: process
    begin
        wait for 2 ns;
        assert encabezado = "0000000000" report "Fallo al reiniciar IR" severity failure;
        reset <= '0';
        ldir <= '1';
        palabra <= "0001" & "01" & "10" & "00"; -- SUM R3, R1
        wait for 2 ns;
        assert encabezado = "0000000000" report "IR cargo antes del flanco" severity failure;
        wait until rising_edge(clk);
        wait for 1 ns;
        assert encabezado = "0001011000" and coop = "0001" and m = "01"
               and rd = "10" and rf = "00" report "Campos SUM incorrectos" severity failure;

        -- MOV R2, #422. Luego MEM_P presenta los 10 bits bajos del inmediato.
        palabra <= "0000" & "00" & "01" & "01";
        wait until rising_edge(clk);
        wait for 1 ns;
        ldir <= '0';
        palabra <= "0000100010"; -- 022 hexadecimal
        wait until rising_edge(clk);
        wait for 1 ns;
        assert encabezado = "0000000101" and coop = "0000" and m = "00"
               and rd = "01" and rf = "01" report "El operando reemplazo la cabecera MOV" severity failure;
        assert (rf(0) & palabra) = "10000100010" report "Se perdio el bit extra del inmediato" severity failure;

        reset <= '1';
        wait for 1 ns;
        assert encabezado = "0000000000" report "El reset no fue asincrono" severity failure;
        report "IR correcto" severity note;
        fin <= true;
        wait;
    end process;
end prueba;
