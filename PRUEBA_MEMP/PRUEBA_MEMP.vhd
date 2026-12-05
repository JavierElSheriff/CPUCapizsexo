-------------------------------------------------------------------------------
--
-- Company : Universidad Miguel Hernandez
-- Engineer: javie
-- 
-- Create Date:    28/11/2026 23:49:52
-- Project Name:   PRUEBA_MEMP
-- Module Name:    PRUEBA_MEMP.vhd
-- Description:
--
-- Additional Comments:
--
-------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

-- Conexion PC -> MEMP; sus controles vendran de la unidad de control.
entity PRUEBA_PC_MEMP is
    port (
        clk, reset, ldpc, cntpc : in  std_logic;
        dato_in                : in  std_logic_vector(9 downto 0);
        direccion, palabra     : out std_logic_vector(9 downto 0)
    );
end PRUEBA_PC_MEMP;

architecture rtl of PRUEBA_PC_MEMP is
    signal direccion_pc : std_logic_vector(9 downto 0);
begin
    contador_programa: entity work.PC(rtl)
        port map (
            clk => clk, reset => reset, ldpc => ldpc, cntpc => cntpc,
            dato_in => dato_in, direccion => direccion_pc
        );

    memoria_programa: entity work.MEM_P(rtl)
        port map (
            direccion => direccion_pc,
            palabra => palabra
        );

    direccion <= direccion_pc;
end rtl;
