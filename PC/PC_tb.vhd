-------------------------------------------------------------------------------
--
-- Company : Universidad Miguel Hernandez
-- Engineer: javie
-- 
-- Create Date:    19/11/2026 23:08:00
-- Project Name:   PC
-- Module Name:    PC_tb.vhd
-- Description:
--
-- Additional Comments:
--
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity PC_tb is
end PC_tb;

architecture prueba of PC_tb is
    signal clk : std_logic := '0';
    signal terminado : boolean := false;
    signal reset : std_logic := '1';
    signal ldpc, cntpc : std_logic := '0';
    signal dato_in : std_logic_vector(9 downto 0) := (others => '0');
    signal direccion : std_logic_vector(9 downto 0);
begin
    reloj: process
    begin
        while not terminado loop
            clk <= '0';
            wait for 10 ns;
            clk <= '1';
            wait for 10 ns;
        end loop;
        clk <= '0';
        wait;
    end process;

    dut: entity work.PC(rtl)
        port map (
            clk => clk,
            reset => reset,
            ldpc => ldpc,
            cntpc => cntpc,
            dato_in => dato_in,
            direccion => direccion
        );

    estimulos: process
        procedure comprobar(esperado : natural) is
        begin
            assert direccion = std_logic_vector(to_unsigned(esperado, 10))
                report "PC incorrecto. Esperado " & integer'image(esperado)
                severity failure;
        end comprobar;

        procedure esperar_captura(esperado : natural) is
        begin
            wait until rising_edge(clk);
            wait for 1 ns;
            comprobar(esperado);
        end esperar_captura;
    begin
        -- Reset inicial asincrono, antes del primer flanco.
        wait for 1 ns;
        comprobar(0);
        reset <= '0';
        esperar_captura(0);

        -- El dato de entrada no afecta al PC con ambas cargas desactivadas.
        dato_in <= std_logic_vector(to_unsigned(17, 10));
        wait for 3 ns;
        comprobar(0);
        esperar_captura(0);

        -- LDPC carga solamente en el flanco de subida.
        dato_in <= std_logic_vector(to_unsigned(37, 10));
        ldpc <= '1';
        wait for 3 ns;
        comprobar(0);
        esperar_captura(37);

        dato_in <= std_logic_vector(to_unsigned(900, 10));
        wait for 3 ns;
        comprobar(37);
        esperar_captura(900);

        -- Conservar la direccion aunque cambie dato_in.
        ldpc <= '0';
        dato_in <= std_logic_vector(to_unsigned(123, 10));
        wait for 3 ns;
        comprobar(900);
        esperar_captura(900);

        cntpc <= '1';
        for esperado in 901 to 903 loop
            esperar_captura(esperado);
        end loop;

        -- La carga tiene prioridad sobre el incremento.
        ldpc <= '1';
        dato_in <= std_logic_vector(to_unsigned(512, 10));
        esperar_captura(512);
        ldpc <= '0';
        esperar_captura(513);

        -- Limite de diez bits: 1023 + 1 vuelve a cero.
        ldpc <= '1';
        cntpc <= '0';
        dato_in <= std_logic_vector(to_unsigned(1023, 10));
        esperar_captura(1023);
        ldpc <= '0';
        cntpc <= '1';
        esperar_captura(0);

        -- Cargar explicitamente la direccion cero.
        ldpc <= '1';
        cntpc <= '0';
        dato_in <= (others => '0');
        esperar_captura(0);

        dato_in <= std_logic_vector(to_unsigned(1023, 10));
        cntpc <= '1';
        esperar_captura(1023);

        -- Reset desde un valor no cero y con LDPC/CNTPC activos.
        -- Debe actuar inmediatamente, incluso entre flancos.
        wait for 2 ns;
        reset <= '1';
        dato_in <= std_logic_vector(to_unsigned(321, 10));
        wait for 1 ns;
        comprobar(0);
        esperar_captura(0);

        reset <= '0';
        esperar_captura(321);
        ldpc <= '0';
        cntpc <= '0';
        esperar_captura(321);

        report "PC correcto: reset, carga, incremento, retencion y desbordamiento."
            severity note;
        terminado <= true;
        wait;
    end process;
end prueba;