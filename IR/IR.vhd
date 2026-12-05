-------------------------------------------------------------------------------
--
-- Company : Universidad Miguel Hernandez
-- Engineer: javie
-- 
-- Create Date:    27/11/2026 22:46:15
-- Project Name:   IR
-- Module Name:    IR.vhd
-- Description:
--
-- Additional Comments:
--
-------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

entity IR is
    port (
        clk, reset, ldir : in  std_logic;
        palabra          : in  std_logic_vector(9 downto 0);
        encabezado       : out std_logic_vector(9 downto 0);
        coop             : out std_logic_vector(3 downto 0);
        m, rd, rf        : out std_logic_vector(1 downto 0)
    );
end IR;

architecture rtl of IR is
    signal guardado : std_logic_vector(9 downto 0);
begin
    -- LDIR solo se activa cuando la palabra de MEM_P es una cabecera.
    process(clk, reset)
    begin
        if reset = '1' then
            guardado <= (others => '0');
        elsif rising_edge(clk) then
            if ldir = '1' then
                guardado <= palabra;
            end if;
        end if;
    end process;

    encabezado <= guardado;
    coop <= guardado(9 downto 6);
    m    <= guardado(5 downto 4);
    rd   <= guardado(3 downto 2);
    rf   <= guardado(1 downto 0); -- En modo inmediato, RF(0) extiende el dato.
end rtl;