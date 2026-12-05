-------------------------------------------------------------------------------
--
-- Company : Universidad Miguel Hernandez
-- Engineer: javie
-- 
-- Create Date:    19/11/2026 23:08:00
-- Project Name:   PC
-- Module Name:    PC.vhd
-- Description:
--
-- Additional Comments:
--
-------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity PC is
    port (
        clk, reset, ldpc, cntpc : in  std_logic;
        dato_in                : in  std_logic_vector(9 downto 0);
        direccion              : out std_logic_vector(9 downto 0)
    );
end PC;

architecture rtl of PC is
    signal contador : unsigned(9 downto 0);
begin
    -- Prioridad: reset, cargar una direccion, incrementar, conservar.
    process(clk, reset)
    begin
        if reset = '1' then
            contador <= (others => '0');
        elsif rising_edge(clk) then
            if ldpc = '1' then
                contador <= unsigned(dato_in);
            elsif cntpc = '1' then
                contador <= contador + 1;
            end if;
        end if;
    end process;

    direccion <= std_logic_vector(contador);
end rtl;
