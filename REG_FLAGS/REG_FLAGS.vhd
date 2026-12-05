-------------------------------------------------------------------------------
--
-- Company : Universidad Miguel Hernandez
-- Engineer: javie
-- 
-- Create Date:    27/11/2026 22:49:03
-- Project Name:   REG_FLAGS
-- Module Name:    REG_FLAGS.vhd
-- Description:
--
-- Additional Comments:
--
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity REG_FLAGS is
    port (clk, reset, ldflags : in std_logic;
          comparacion : in std_logic_vector(1 downto 0);
          flags : out std_logic_vector(1 downto 0));
end REG_FLAGS;

architecture rtl of REG_FLAGS is
begin
    process(clk, reset)
    begin
        if reset = '1' then
            flags <= "00";
        elsif rising_edge(clk) then
            if ldflags = '1' then
                flags <= comparacion;
            end if;
        end if;
    end process;
end rtl;

