-------------------------------------------------------------------------------
--
-- Company : Universidad Miguel Hernandez
-- Engineer: javie
-- 
-- Create Date:    27/11/2026 22:50:35
-- Project Name:   MEM_D
-- Module Name:    MEM_D_tb.vhd
-- Description:
--
-- Additional Comments:
--
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity MEM_D_tb is
    generic (ANCHO_DIR : positive := 10);
end MEM_D_tb;

architecture prueba of MEM_D_tb is
    -- Dos posiciones distintas que comparten todos los bits de direccion salvo el mayor.
    constant BASE : natural := 2**(ANCHO_DIR-1)-1;
    constant TOPE : natural := 2**ANCHO_DIR-1;
    signal clk, rw   : std_logic := '0';
    signal terminado : boolean := false;
    signal direccion : std_logic_vector(ANCHO_DIR-1 downto 0) := (others => '0');
    signal dato_in   : std_logic_vector(10 downto 0) := (others => '0');
    signal dato_out  : std_logic_vector(10 downto 0);
begin
    dut: entity work.MEM_D(rtl)
        generic map (ANCHO_DIR => ANCHO_DIR)
        port map (clk => clk, rw => rw, direccion => direccion,
                  dato_in => dato_in, dato_out => dato_out);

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
        direccion <= std_logic_vector(to_unsigned(BASE, ANCHO_DIR));
        dato_in <= std_logic_vector(to_unsigned(16#413#, 11));
        rw <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;
        assert unsigned(dato_out) = 16#413# report "Error al escribir 413" severity failure;

        direccion <= std_logic_vector(to_unsigned(TOPE, ANCHO_DIR));
        dato_in <= std_logic_vector(to_unsigned(16#7FF#, 11));
        wait until rising_edge(clk);
        wait for 1 ns;
        assert unsigned(dato_out) = 16#7FF# report "Error al escribir 7FF" severity failure;

        -- Vuelve a BASE entre flancos: lectura inmediata sin confundir BASE y TOPE.
        direccion <= std_logic_vector(to_unsigned(BASE, ANCHO_DIR));
        dato_in <= std_logic_vector(to_unsigned(16#022#, 11));
        wait for 1 ns;
        assert unsigned(dato_out) = 16#413# report "Error en lectura asincrona" severity failure;
        wait until falling_edge(clk);
        wait for 1 ns;
        assert unsigned(dato_out) = 16#413# report "Escritura en flanco de bajada" severity failure;

        rw <= '0';
        wait until rising_edge(clk);
        wait for 1 ns;
        assert unsigned(dato_out) = 16#413# report "Escritura con RW=0" severity failure;
        rw <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;
        assert unsigned(dato_out) = 16#022# report "Error al sobrescribir BASE" severity failure;

        rw <= '0';
        direccion <= std_logic_vector(to_unsigned(TOPE, ANCHO_DIR));
        wait for 1 ns;
        assert unsigned(dato_out) = 16#7FF# report "Otra posicion se modifico" severity failure;
        report "MEM_D correcta" severity note;
        terminado <= true;
        wait;
    end process;
end prueba;