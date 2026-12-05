library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity MEM_P is
    port (
        direccion : in std_logic_vector(9 downto 0);
        palabra : out std_logic_vector(9 downto 0)
    );
end MEM_P;

architecture rtl of MEM_P is
    type memoria_t is array (0 to 1023) of std_logic_vector(11 downto 0);
    constant contenido : memoria_t := (
        x"300",          -- IN R1. Pon x en los switches y pulsa Enter.
        x"304",          -- IN R2. Pon y en los switches y pulsa Enter otra vez.
        x"019",          -- MOV R3, R2
        x"0C8", x"003",  -- MUL R3, #003
        x"058",          -- SUM R3, R1
        x"0D2",          -- MUL R1, R3
        x"0C4", x"006",  -- MUL R2, #006
        x"051",          -- SUM R1, R2
        x"040", x"0C0",  -- SUM R1, #192 decimal
        x"310",          -- OUT R1. Para x=8 e y=14, el display muestra 2A4.
        x"3C0",          -- FIN
        others => x"000"
    );
begin
    palabra <= (others => 'X') when is_x(direccion) else
               contenido(to_integer(unsigned(direccion)))(9 downto 0);
end rtl;
