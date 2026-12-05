-------------------------------------------------------------------------------
--
-- Company : Universidad Miguel Hernandez
-- Engineer: javie
-- 
-- Create Date:    19/11/2026 23:12:01
-- Project Name:   MEM_P
-- Module Name:    MEM_P_tb.vhd
-- Description:
--
-- Additional Comments:
--
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity MEM_P_tb is
end MEM_P_tb;

architecture prueba of MEM_P_tb is
    signal clk : std_logic := '0';
    signal terminado : boolean := false;
    signal direccion : std_logic_vector(9 downto 0) := (others => '0');
    signal palabra : std_logic_vector(9 downto 0);

    type programa_t is array (natural range <>) of std_logic_vector(11 downto 0);
    constant esperado : programa_t := (
        x"000", x"008",  -- MOV R1, #008   R1 = x
    	x"004", x"00E",  -- MOV R2, #00E   R2 = y (14 decimal)
    	x"019",          -- MOV R3, R2     R3 = y
    	x"0C8", x"003",  -- MUL R3, #003   R3 = 3*y
    	x"058",          -- SUM R3, R1     R3 = x + 3*y
    	x"0D2",          -- MUL R1, R3     R1 = x * (x + 3*y)
    	x"0C4", x"006",  -- MUL R2, #006   R2 = 6*y
    	x"051",        -- SUM R1, R2     R1 = 1E4 hex (484 decimal)
    	x"040", x"0C0",
		x"3C0"        -- FIN	
    );
begin
    -- Referencia visual de 20 ns; la ROM responde a la direccion.
    reloj: process
    begin
        while not terminado loop
            clk <= '0';
            wait for 10 ns;
            clk <= '1';
            wait for 10 ns;
        end loop;
        clk <= '0';
        wait;
    end process;

    dut: entity work.MEM_P(rtl)
        port map (
            direccion => direccion,
            palabra => palabra
        );

    estimulos: process
        variable palabra_esperada : std_logic_vector(9 downto 0);
    begin
        for indice in 0 to 1023 loop
            wait until rising_edge(clk);
            direccion <= std_logic_vector(to_unsigned(indice, 10));
            wait for 1 ns;

            if indice <= esperado'high then
                palabra_esperada := esperado(indice)(9 downto 0);
            else
                palabra_esperada := (others => '0');
            end if;

            assert palabra = palabra_esperada
                report "MEM_P: palabra incorrecta en direccion " & integer'image(indice)
                severity failure;
        end loop;

        report "MEM_P correcta: programa y 1024 posiciones verificadas."
            severity note;
        terminado <= true;
        wait;
    end process;
end prueba;
