-------------------------------------------------------------------------------
--
-- Company : Universidad Miguel Hernandez
-- Engineer: javie
-- 
-- Create Date:    19/11/2026 23:12:01
-- Project Name:   MEM_P
-- Module Name:    MEM_P.vhd
-- Description:
--
-- Additional Comments:
--
-------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity MEM_P is
    port (
        direccion : in  std_logic_vector(9 downto 0);
        palabra   : out std_logic_vector(9 downto 0)
    );
end MEM_P;

architecture rtl of MEM_P is
    type memoria_t is array (0 to 1023) of std_logic_vector(11 downto 0);
    constant contenido : memoria_t := (
    	x"000", x"008",  -- MOV R1, #008   R1 = x
    	x"004", x"00E",  -- MOV R2, #00E   R2 = y (14 decimal)
    	x"019",          -- MOV R3, R2     R3 = y
    	x"0C8", x"003",  -- MUL R3, #003   R3 = 3*y
    	x"058",          -- SUM R3, R1     R3 = x + 3*y
    	x"0D2",          -- MUL R1, R3     R1 = x * (x + 3*y)
    	x"0C4", x"006",  -- MUL R2, #006   R2 = 6*y
    	x"051",          -- SUM R1, R2     R1 = 1E4 hex (484 decimal)
		x"040", x"0C0",
    	x"3C0",          -- FIN
    	others => x"000"			
    );
begin
    palabra <= (others => 'X') when is_x(direccion) else
               contenido(to_integer(unsigned(direccion)))(9 downto 0);
end rtl;
