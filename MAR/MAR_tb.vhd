-------------------------------------------------------------------------------
--
-- Company : Universidad Miguel Hernandez
-- Engineer: javie
-- 
-- Create Date:    27/11/2026 22:46:44
-- Project Name:   MAR
-- Module Name:    MAR_tb.vhd
-- Description:
--
-- Additional Comments:
--
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity MAR_tb is
    generic (ANCHO_DIR : positive := 10);
end MAR_tb;

architecture prueba of MAR_tb is
    subtype dir_t is std_logic_vector(ANCHO_DIR - 1 downto 0);
    constant CERO : dir_t := (others => '0');
    constant ALTA : dir_t := (others => '1');
    signal clk : std_logic := '0';
    signal reset : std_logic := '1';
    signal ldmar : std_logic := '0';
    signal dato_in : dir_t := CERO;
    signal direccion : dir_t;
    signal terminado : boolean := false;
begin
    dut: entity work.MAR(rtl)
        generic map (ANCHO_DIR => ANCHO_DIR)
        port map (clk => clk, reset => reset, ldmar => ldmar,
                  dato_in => dato_in, direccion => direccion);

    reloj: process
    begin
        while not terminado loop
            wait for 10 ns;
            clk <= not clk;
        end loop;
        wait;
    end process;

    estimulos: process
    begin
        wait for 1 ns;
        assert direccion = CERO report "Fallo en reset inicial" severity failure;
        reset <= '0';
        ldmar <= '1';
        dato_in <= ALTA;
        wait for 2 ns;
        assert direccion = CERO report "Cargo antes del flanco" severity failure;
        wait until rising_edge(clk);
        wait for 1 ns;
        assert direccion = ALTA report "Fallo al cargar la direccion alta" severity failure;

        ldmar <= '0';
        dato_in <= CERO;
        wait until rising_edge(clk);
        wait for 1 ns;
        assert direccion = ALTA report "Cambio con LDMAR desactivado" severity failure;

        reset <= '1';
        ldmar <= '1';
        dato_in <= ALTA;
        wait for 1 ns;
        assert direccion = CERO report "Reset no actuo entre flancos" severity failure;
        wait until rising_edge(clk);
        wait for 1 ns;
        assert direccion = CERO report "LDMAR tuvo prioridad sobre reset" severity failure;

        report "MAR correcto" severity note;
        terminado <= true;
        wait;
    end process;
end prueba;
