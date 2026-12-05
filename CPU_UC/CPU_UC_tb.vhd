library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity CPU_UC_tb is end CPU_UC_tb;

architecture prueba of CPU_UC_tb is
    -- La MEM_P actual contiene tres MOV y un MUL en ocho palabras.
    signal clk : std_logic := '0';
    signal reset : std_logic := '1';
    signal terminado : boolean := false;
    signal pc, ir : std_logic_vector(9 downto 0);
    signal cnt : unsigned(2 downto 0);
    signal control : std_logic_vector(25 downto 0);
    signal r1, r2, r3, mbr, dato_memd : std_logic_vector(10 downto 0);
begin
    clk <= not clk after 10 ns when not terminado else '0';
    cpu: entity work.CPU_UC(rtl)
        port map (clk => clk, reset => reset, pc => pc, ir => ir, paso => cnt,
                  palabra_uc => control, valor_r1 => r1, valor_r2 => r2,
                  valor_r3 => r3, valor_mbr => mbr, salida_memd => dato_memd,
                  salida_puerto => open);

    process
    begin
        wait for 5 ns;
        reset <= '0';

        wait until rising_edge(clk) and control(2) = '1';
        wait for 1 ns;

        report "FIN ejecutado" severity note;
        terminado <= true;
        wait;
    end process;
end prueba;