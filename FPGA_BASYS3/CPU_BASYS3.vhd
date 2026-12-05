library ieee;
use ieee.std_logic_1164.all;

library unisim;
use unisim.vcomponents.all;

entity CPU_BASYS3 is
    generic (
        CICLOS_ANTIRREBOTE : positive := 100_000;
        CICLOS_POR_DIGITO : integer range 3 to integer'high := 10_000
    );
    port (
        CLK100MHZ : in std_logic;
        btnC, btnU : in std_logic;
        sw : in std_logic_vector(10 downto 0);
        seg : out std_logic_vector(6 downto 0);
        an : out std_logic_vector(3 downto 0);
        dp : out std_logic
    );
end CPU_BASYS3;

architecture rtl of CPU_BASYS3 is
    signal clk_placa, clk_mmcm, clk_cpu : std_logic;
    signal clk_fb, clk_fb_buf, reloj_listo : std_logic;
    signal reset_pipe : std_logic_vector(1 downto 0) := "11";
    signal reset_cpu : std_logic;
    signal alto, medio, bajo : std_logic_vector(6 downto 0);
    signal ciclos : natural range 0 to CICLOS_POR_DIGITO - 1 := 0;
    signal digito : natural range 0 to 2 := 0;

    attribute ASYNC_REG : string;
    attribute ASYNC_REG of reset_pipe : signal is "TRUE";
begin
    -- El MMCM toma 100 MHz y entrega 10 MHz para la CPU y los displays.
    entrada_reloj: IBUF port map (I => CLK100MHZ, O => clk_placa);
    reloj: MMCME2_BASE
        generic map (
            CLKIN1_PERIOD => 10.0,
            DIVCLK_DIVIDE => 1,
            CLKFBOUT_MULT_F => 8.0,
            CLKOUT0_DIVIDE_F => 80.0
        )
        port map (
            CLKIN1 => clk_placa, CLKFBIN => clk_fb_buf,
            CLKFBOUT => clk_fb, CLKFBOUTB => open,
            CLKOUT0 => clk_mmcm, CLKOUT0B => open,
            CLKOUT1 => open, CLKOUT1B => open, CLKOUT2 => open, CLKOUT2B => open,
            CLKOUT3 => open, CLKOUT3B => open,
            CLKOUT4 => open, CLKOUT5 => open, CLKOUT6 => open,
            LOCKED => reloj_listo, PWRDWN => '0', RST => '0'
        );
    realimentacion: BUFG port map (I => clk_fb, O => clk_fb_buf);
    distribucion: BUFG port map (I => clk_mmcm, O => clk_cpu);

    reinicio: process(clk_cpu, btnU, reloj_listo)
    begin
        if btnU = '1' or reloj_listo /= '1' then
            reset_pipe <= "11";
        elsif rising_edge(clk_cpu) then
            reset_pipe <= reset_pipe(0) & '0';
        end if;
    end process;
    reset_cpu <= reset_pipe(1);

    equipo: entity work.CPU_IO(rtl)
        generic map (CICLOS_ANTIRREBOTE => CICLOS_ANTIRREBOTE)
        port map (
            clk => clk_cpu, reset => reset_cpu, enter => btnC, switches => sw,
            entrada_pendiente => open, salida => open,
            seg_alto => alto, seg_medio => medio, seg_bajo => bajo
        );

    dp <= '1'; -- Punto decimal apagado.

    multiplexar: process(clk_cpu, reset_cpu)
        variable patron : std_logic_vector(6 downto 0);
    begin
        if reset_cpu = '1' then
            ciclos <= 0;
            digito <= 0;
            seg <= (others => '1');
            an <= (others => '1');
        elsif rising_edge(clk_cpu) then
            if ciclos = CICLOS_POR_DIGITO - 1 then
                an <= (others => '1');
                ciclos <= 0;
                if digito = 2 then
                    digito <= 0;
                else
                    digito <= digito + 1;
                end if;
            else
                ciclos <= ciclos + 1;
                if ciclos = 0 then
                    case digito is
                        when 0 => patron := bajo;
                        when 1 => patron := medio;
                        when 2 => patron := alto;
                    end case;
                    -- CPU_IO devuelve a..g activos en alto, con a en el bit 6.
                    -- En el XDC de Basys 3, seg(0) es a y el segmento se enciende con 0.
                    for i in 0 to 6 loop
                        seg(i) <= not patron(6 - i);
                    end loop;
                elsif ciclos = 1 then
                    -- Los segmentos se estabilizan antes de habilitar el siguiente anodo.
                    case digito is
                        when 0 => an <= "1110";
                        when 1 => an <= "1101";
                        when 2 => an <= "1011";
                    end case;
                end if;
            end if;
        end if;
    end process;
end rtl;
