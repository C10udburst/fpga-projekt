library ieee;
use ieee.std_logic_1164.all;

entity N7SEG is
    port (
        n_input   : in natural range 0 to 15;
        blank     : in std_logic;
        seven_seg : out std_logic_vector(6 downto 0)
    );
end entity N7SEG;

architecture rtl of N7SEG is
    signal output : std_logic_vector(6 downto 0);
begin
    -- Basys-3 7-seg jest aktywne stanem niskim.
    seven_seg <= not output when blank = '0' else "1111111";

    process(n_input)
    begin
        case n_input is
            when 0      => output <= "0111111";
            when 1      => output <= "0000110";
            when 2      => output <= "1011011";
            when 3      => output <= "1001111";
            when 4      => output <= "1100110";
            when 5      => output <= "1101101";
            when 6      => output <= "1111101";
            when 7      => output <= "0000111";
            when 8      => output <= "1111111";
            when 9      => output <= "1101111";
            when others => output <= "0000000";
        end case;
    end process;
end architecture rtl;
