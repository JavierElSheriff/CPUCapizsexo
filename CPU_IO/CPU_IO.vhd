library ieee;
use ieee.std_logic_1164.all;

entity CPU_IO is
    generic (CICLOS_ANTIRREBOTE : positive := 500000);
    port (
        clk, reset, enter : in std_logic;
        switches : in std_logic_vector(10 downto 0);
        entrada_pendiente : out std_logic;
        salida : out std_logic_vector(10 downto 0);
        seg_alto, seg_medio, seg_bajo : out std_logic_vector(6 downto 0)
    );
end CPU_IO;

architecture rtl of CPU_IO is
    signal dato_entrada, dato_salida : std_logic_vector(10 downto 0);
    signal dato_listo, dato_leido : std_logic;
begin
    entrada_pendiente <= dato_listo;
    salida <= dato_salida;

    cpu: entity work.CPU_UC(rtl)
        port map (
            clk => clk, reset => reset,
            pc => open, ir => open, paso => open, palabra_uc => open,
            valor_r1 => open, valor_r2 => open, valor_r3 => open,
            valor_mbr => open, salida_memd => open,
            entrada_puerto => dato_entrada, salida_puerto => dato_salida,
            entrada_lista => dato_listo, entrada_leida => dato_leido
        );

    puertos: entity work.PUERTOS_IO(rtl)
        generic map (CICLOS_ANTIRREBOTE => CICLOS_ANTIRREBOTE)
        port map (
            clk => clk, reset => reset, enter => enter, switches => switches,
            entrada_leida => dato_leido, entrada_puerto => dato_entrada,
            entrada_lista => dato_listo, salida_puerto => dato_salida,
            seg_alto => seg_alto, seg_medio => seg_medio, seg_bajo => seg_bajo
        );
end rtl;
