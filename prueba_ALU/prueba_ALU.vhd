-------------------------------------------------------------------------------
--
-- Company : Universidad Miguel Hernandez
-- Engineer: javie
-- 
-- Create Date:    16/11/2026 11:45:52
-- Project Name:   prueba_ALU
-- Module Name:    prueba_ALU.vhd
-- Description:
--
-- Additional Comments:
--
-------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

entity prueba_ALU is
    port (
        clk, reset             : in  std_logic;
        ldr1, ldr2, ldr3, ldmbr : in  std_logic;
        dato_mbr               : in  std_logic_vector(10 downto 0);
        sel_ma, sel_mb         : in  std_logic_vector(1 downto 0);
        operacion              : in  std_logic_vector(3 downto 0);

        r1, r2, r3, mbr         : out std_logic_vector(10 downto 0);
        resultado              : out std_logic_vector(10 downto 0);
        es_negativo, error_div  : out std_logic
    );
end prueba_ALU;

architecture rtl of prueba_ALU is

    signal valor_r1, valor_r2, valor_r3, valor_mbr :
        std_logic_vector(10 downto 0);

    signal a, b, resultado_alu :
        std_logic_vector(10 downto 0);

begin

    banco: entity work.registros(rtl)
        port map (
            clk      => clk,
            reset    => reset,
            ldr1     => ldr1,
            ldr2     => ldr2,
            ldr3     => ldr3,
            ldmbr    => ldmbr,
            dato_alu => resultado_alu,
            dato_mbr => dato_mbr,
            r1       => valor_r1,
            r2       => valor_r2,
            r3       => valor_r3,
            mbr      => valor_mbr
        );

    -- MUXA: selecciona el primer operando.
    -- 00 = R1, 01 = R2, 10 = R3, 11 = MBR.
    with sel_ma select
        a <= valor_r1  when "00",
             valor_r2  when "01",
             valor_r3  when "10",
             valor_mbr when "11",
             (others => '0') when others;

    -- MUXB: selecciona el segundo operando.
    with sel_mb select
        b <= valor_r1  when "00",
             valor_r2  when "01",
             valor_r3  when "10",
             valor_mbr when "11",
             (others => '0') when others;

    calculadora: entity work.ALU(rtl)
        port map (
            a           => a,
            b           => b,
            operacion   => operacion,
            resultado   => resultado_alu,
            es_negativo => es_negativo,
            error_div   => error_div
        );

    -- Salidas visibles en la simulacion.
    r1        <= valor_r1;
    r2        <= valor_r2;
    r3        <= valor_r3;
    mbr       <= valor_mbr;
    resultado <= resultado_alu;

end rtl;