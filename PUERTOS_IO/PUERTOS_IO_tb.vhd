library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity PUERTOS_IO_tb is end PUERTOS_IO_tb;

architecture prueba of PUERTOS_IO_tb is
    signal clk, enter, entrada_leida : std_logic := '0';
    signal reset : std_logic := '1';
    signal switches, salida_puerto : std_logic_vector(10 downto 0) := (others => '0');
    signal entrada_puerto : std_logic_vector(10 downto 0);
    signal entrada_lista : std_logic;
    signal seg_alto, seg_medio, seg_bajo : std_logic_vector(6 downto 0);
    signal terminado : boolean := false;
begin
    clk <= not clk after 5 ns when not terminado else '0';

    dut: entity work.PUERTOS_IO(rtl)
        generic map (CICLOS_ANTIRREBOTE => 3)
        port map (
            clk => clk, reset => reset, enter => enter, switches => switches,
            entrada_leida => entrada_leida, entrada_puerto => entrada_puerto,
            entrada_lista => entrada_lista, salida_puerto => salida_puerto,
            seg_alto => seg_alto, seg_medio => seg_medio, seg_bajo => seg_bajo
        );

    estimulos: process
        procedure ciclos(n : positive) is
        begin
            for i in 1 to n loop
                wait until rising_edge(clk);
                wait for 1 ns;
            end loop;
        end procedure;
    begin
        ciclos(1);
        assert entrada_lista = '0' and unsigned(entrada_puerto) = 0
            report "Reset debe vaciar la entrada" severity failure;
        assert seg_alto = "1111110" and seg_medio = "1111110" and seg_bajo = "1111110"
            report "El display debe decodificar 000" severity failure;
        reset <= '0';
        switches <= std_logic_vector(to_unsigned(16#2A4#, 11));
        ciclos(6);
        assert entrada_lista = '0' report "Cambiar switches no debe confirmar el dato" severity failure;

        enter <= '1';
        ciclos(1);
        enter <= '0';
        ciclos(6);
        assert entrada_lista = '0' report "Un rebote corto no debe confirmar el dato" severity failure;
        enter <= '1';
        ciclos(6);
        assert entrada_lista = '1' and unsigned(entrada_puerto) = 16#2A4#
            report "Enter debe guardar el valor de los switches" severity failure;

        switches <= std_logic_vector(to_unsigned(16#7FF#, 11));
        entrada_leida <= '1';
        ciclos(1);
        entrada_leida <= '0';
        ciclos(6);
        assert entrada_lista = '0' and unsigned(entrada_puerto) = 16#2A4#
            report "Mantener Enter presionado no debe volver a confirmar" severity failure;

        enter <= '0';
        ciclos(6);
        enter <= '1';
        ciclos(6);
        assert entrada_lista = '1' and unsigned(entrada_puerto) = 16#7FF#
            report "La siguiente pulsacion debe capturar los 11 bits" severity failure;

        enter <= '0';
        switches <= std_logic_vector(to_unsigned(16#001#, 11));
        ciclos(6);
        enter <= '1';
        ciclos(6);
        assert entrada_lista = '1' and unsigned(entrada_puerto) = 16#7FF#
            report "Un dato pendiente debe conservarse hasta que la CPU lo lea" severity failure;

        salida_puerto <= std_logic_vector(to_unsigned(16#2A4#, 11));
        wait for 1 ns;
        assert seg_alto = "1101101" and seg_medio = "1110111" and seg_bajo = "0110011"
            report "Patrones de segmentos incorrectos para 2A4" severity failure;
        salida_puerto <= std_logic_vector(to_unsigned(16#7FF#, 11));
        wait for 1 ns;
        assert seg_alto = "1110000" and seg_medio = "1000111" and seg_bajo = "1000111"
            report "Patrones de segmentos incorrectos para 7FF" severity failure;

        report "PUERTOS_IO verificado: switches, Enter, antirrebote y displays HEX" severity note;
        terminado <= true;
        wait;
    end process;
end prueba;
