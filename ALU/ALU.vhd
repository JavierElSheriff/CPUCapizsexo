-------------------------------------------------------------------------------
--
-- Company : Universidad Miguel Hernandez
-- Engineer: javie
-- 
-- Create Date:    16/11/2026 11:40:51
-- Project Name:   ALU
-- Module Name:    ALU.vhd
-- Description:
--
-- Additional Comments:
--
-------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ALU is
    port (
        a, b        : in  std_logic_vector(10 downto 0);
        operacion   : in  std_logic_vector(3 downto 0);
        resultado   : out std_logic_vector(10 downto 0);
        es_negativo : out std_logic;
        error_div   : out std_logic;
        comparacion : out std_logic_vector(1 downto 0) -- 01 mayor, 10 igual, 11 menor
    );
end ALU;

architecture rtl of ALU is
    subtype dato_u is unsigned(10 downto 0);

    function dividir(dividendo, divisor : dato_u) return dato_u is
        variable numerador : dato_u;
        variable cociente, resto : dato_u;
        variable denominador, parcial, diferencia : unsigned(11 downto 0);
    begin
        numerador := dividendo;
        denominador := '0' & divisor;

        -- synthesis translate_off
        numerador := to_01(dividendo, 'X');
        denominador := '0' & to_01(divisor, 'X');
        if numerador(10) = 'X' or denominador(10) = 'X' then
            return (others => 'X');
        end if;
        assert denominador /= 0 report "DIV, MOD, or REM by zero" severity error;
        -- synthesis translate_on

        cociente := (others => '0');
        resto := (others => '0');
        for i in 10 downto 0 loop
            parcial := resto & numerador(i);
            diferencia := parcial - denominador;
            -- El bit extra indica prestamo. En ese caso se conserva el parcial.
            if diferencia(11) = '0' then
                cociente(i) := '1';
                resto := diferencia(10 downto 0);
            else
                resto := parcial(10 downto 0);
            end if;
        end loop;
        return cociente;
    end function;
begin
    -- Calculo combinacional con operandos sin signo de 11 bits.
    process(a, b, operacion)
        variable producto : unsigned(21 downto 0);
    begin
        resultado <= (others => '0');
        es_negativo <= '0';
        error_div <= '0';
        comparacion <= "00";

        case operacion is
            when "0000" => -- MOV: pasar A
                resultado <= a;
            when "0001" => -- SUM: conservar los 11 bits inferiores
                resultado <= std_logic_vector(unsigned(a) + unsigned(b));
            when "0010" => -- RES: complemento a dos si A es menor que B
                resultado <= std_logic_vector(unsigned(a) - unsigned(b));
                if unsigned(a) < unsigned(b) then
                    es_negativo <= '1';
                end if;
            when "0011" => -- MULT: producto de 22 bits, salida de 11 bits
                producto := unsigned(a) * unsigned(b);
                resultado <= std_logic_vector(producto(10 downto 0));
            when "0100" => -- DIV: cociente entero
                if b = "00000000000" then
                    error_div <= '1';
                else
                    resultado <= std_logic_vector(dividir(unsigned(a), unsigned(b)));
                end if;
            when "0101" => -- CMP: la UC habilita LDFLAGS en este paso.
                if is_x(a) or is_x(b) then
                    comparacion <= "XX";
                elsif unsigned(a) > unsigned(b) then
                    comparacion <= "01";
                elsif unsigned(a) = unsigned(b) then
                    comparacion <= "10";
                else
                    comparacion <= "11";
                end if;
            when "0110" => -- OR
                resultado <= a or b;
            when "0111" => -- AND
                resultado <= a and b;
            when "1000" => -- NOT: invertir los 11 bits de A
                resultado <= not a;
            when "1001" => -- SHL: desplazar A un bit hacia la izquierda
                resultado <= a(9 downto 0) & '0';
            when "1010" => -- SHR: desplazar A un bit hacia la derecha
                resultado <= '0' & a(10 downto 1);
            when others =>
                null;
        end case;
    end process;
end rtl;
