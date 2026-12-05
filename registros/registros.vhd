-------------------------------------------------------------------------------
--
-- Company : Universidad Miguel Hernandez
-- Engineer: javie
-- 
-- Create Date:    16/11/2026 11:40:15
-- Project Name:   registros
-- Module Name:    registros.vhd
-- Description:
--
-- Additional Comments:
--
-------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

entity registros is
    port (
        clk, reset             : in  std_logic;
        ldr1, ldr2, ldr3, ldmbr : in  std_logic;
        dato_alu, dato_mbr      : in  std_logic_vector(10 downto 0);
        r1, r2, r3, mbr         : out std_logic_vector(10 downto 0)
    );
end registros;

architecture rtl of registros is
begin
    -- Reset activo en 1; cada registro tiene su habilitacion de carga.
    process(clk, reset)
    begin
        if reset = '1' then
            r1 <= (others => '0');
            r2 <= (others => '0');
            r3 <= (others => '0');
            mbr <= (others => '0');
        elsif rising_edge(clk) then
            if ldr1 = '1' then
                r1 <= dato_alu;
            end if;
            if ldr2 = '1' then
                r2 <= dato_alu;
            end if;
            if ldr3 = '1' then
                r3 <= dato_alu;
            end if;
            if ldmbr = '1' then
                mbr <= dato_mbr;
            end if;
        end if;
    end process;
end rtl;
