-------------------------------------------------------------------------------
--
-- Company : Universidad Miguel Hernandez
-- Engineer: javie
-- 
-- Create Date:    16/11/2026 11:40:51
-- Project Name:   ALU
-- Module Name:    ALU_tb.vhd
-- Description:
--
-- Additional Comments:
--
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ALU_tb is end;
architecture prueba of ALU_tb is
    signal a, b, resultado : std_logic_vector(10 downto 0);
    signal operacion : std_logic_vector(3 downto 0);
    signal comparacion : std_logic_vector(1 downto 0);
    signal es_negativo, error_div : std_logic;
begin
    dut: entity work.ALU(rtl)
        port map (a, b, operacion, resultado, es_negativo, error_div, comparacion);
    process
        procedure caso(op : std_logic_vector(3 downto 0); x, y, esperado : natural;
                       cmp : std_logic_vector(1 downto 0) := "00";
                       neg, div0 : std_logic := '0') is
        begin
            a <= std_logic_vector(to_unsigned(x, 11));
            b <= std_logic_vector(to_unsigned(y, 11));
            operacion <= op;
            wait for 10 ns;
            assert unsigned(resultado) = esperado and comparacion = cmp
                and es_negativo = neg and error_div = div0
                report "ALU incorrecta con A=" & integer'image(x) & " B=" & integer'image(y)
                severity failure;
        end procedure;
    begin
        caso("0000", 37, 4, 37);
        caso("0001", 2047, 1, 0);
        caso("0010", 4, 9, 2043, "00", '1');
        caso("0011", 11, 12, 132);
        caso("0100", 10, 3, 3);
        caso("0100", 15, 0, 0, "00", '0', '1');
        caso("0101", 0, 2047, 0, "11");
        caso("0101", 2047, 0, 0, "01");
        caso("0101", 1024, 1024, 0, "10");
        caso("0110", 3, 5, 7);
        caso("0111", 3, 5, 1);
        caso("1000", 0, 0, 2047);
        caso("1001", 1025, 0, 2);
        caso("1010", 1025, 0, 512);
        report "ALU correcta" severity note;
        wait;
    end process;
end prueba;
