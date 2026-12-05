-------------------------------------------------------------------------------
--
-- Company : Universidad Miguel Hernandez
-- Engineer: javie
-- 
-- Create Date:    27/11/2026 22:46:44
-- Project Name:   MAR
-- Module Name:    MAR.vhd
-- Description:
--
-- Additional Comments:
--
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity MAR is
    generic (ANCHO_DIR : positive := 10);
    port (
        clk, reset, ldmar : in  std_logic;
        dato_in           : in  std_logic_vector(ANCHO_DIR - 1 downto 0);
        direccion         : out std_logic_vector(ANCHO_DIR - 1 downto 0)
    );
end MAR;

architecture rtl of MAR is
begin
    -- La direccion de MEM_D permanece estable mientras ldmar vale cero.
    process(clk, reset)
    begin
        if reset = '1' then
            direccion <= (others => '0');
        elsif rising_edge(clk) then
            if ldmar = '1' then
                direccion <= dato_in;
            end if;
        end if;
    end process;
end rtl;

