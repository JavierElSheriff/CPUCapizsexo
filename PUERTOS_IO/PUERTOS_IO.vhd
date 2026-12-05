library ieee;
use ieee.std_logic_1164.all;

entity PUERTOS_IO is
    generic (CICLOS_ANTIRREBOTE : positive := 500000);
    port (
        clk, reset, enter : in std_logic;
        switches : in std_logic_vector(10 downto 0);
        entrada_leida : in std_logic;
        entrada_puerto : out std_logic_vector(10 downto 0);
        entrada_lista : out std_logic;
        salida_puerto : in std_logic_vector(10 downto 0);
        seg_alto, seg_medio, seg_bajo : out std_logic_vector(6 downto 0)
    );
end PUERTOS_IO;

architecture rtl of PUERTOS_IO is
    signal switches_meta, switches_sync : std_logic_vector(10 downto 0);
    signal enter_meta, enter_sync, enter_estable : std_logic;
    signal ciclos_distinto : natural range 0 to CICLOS_ANTIRREBOTE - 1;
    signal dato_guardado : std_logic_vector(10 downto 0);
    signal pendiente : std_logic;

    -- Mantener juntas las dos etapas que sincronizan las entradas fisicas.
    attribute ASYNC_REG : string;
    attribute ASYNC_REG of switches_meta, switches_sync : signal is "TRUE";
    attribute ASYNC_REG of enter_meta, enter_sync : signal is "TRUE";

    -- Segmentos activos en alto, del bit 6 al 0: a, b, c, d, e, f, g.
    function siete_segmentos(digito : std_logic_vector(3 downto 0)) return std_logic_vector is
    begin
        case digito is
            when "0000" => return "1111110";
            when "0001" => return "0110000";
            when "0010" => return "1101101";
            when "0011" => return "1111001";
            when "0100" => return "0110011";
            when "0101" => return "1011011";
            when "0110" => return "1011111";
            when "0111" => return "1110000";
            when "1000" => return "1111111";
            when "1001" => return "1111011";
            when "1010" => return "1110111";
            when "1011" => return "0011111";
            when "1100" => return "1001110";
            when "1101" => return "0111101";
            when "1110" => return "1001111";
            when "1111" => return "1000111";
            when others => return "0000000";
        end case;
    end function;
begin
    entrada_puerto <= dato_guardado;
    entrada_lista <= pendiente;
    seg_alto <= siete_segmentos('0' & salida_puerto(10 downto 8));
    seg_medio <= siete_segmentos(salida_puerto(7 downto 4));
    seg_bajo <= siete_segmentos(salida_puerto(3 downto 0));

    sincronizar: process(clk, reset)
    begin
        if reset = '1' then
            switches_meta <= (others => '0');
            switches_sync <= (others => '0');
            enter_meta <= '0';
            enter_sync <= '0';
        elsif rising_edge(clk) then
            switches_meta <= switches;
            switches_sync <= switches_meta;
            enter_meta <= enter;
            enter_sync <= enter_meta;
        end if;
    end process;

    capturar: process(clk, reset)
    begin
        if reset = '1' then
            enter_estable <= '0';
            ciclos_distinto <= 0;
            dato_guardado <= (others => '0');
            pendiente <= '0';
        elsif rising_edge(clk) then
            if entrada_leida = '1' then
                pendiente <= '0';
            end if;

            if enter_sync = enter_estable then
                ciclos_distinto <= 0;
            elsif ciclos_distinto = CICLOS_ANTIRREBOTE - 1 then
                enter_estable <= enter_sync;
                ciclos_distinto <= 0;
                -- Una pulsacion confirma una palabra. Si la CPU lee la anterior
                -- en este flanco, se puede guardar la nueva al mismo tiempo.
                if enter_sync = '1' and (pendiente = '0' or entrada_leida = '1') then
                    dato_guardado <= switches_sync;
                    pendiente <= '1';
                end if;
            else
                ciclos_distinto <= ciclos_distinto + 1;
            end if;
        end if;
    end process;
end rtl;
