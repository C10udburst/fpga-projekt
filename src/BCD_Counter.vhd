library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity BCD_Counter is
    generic (
        LIMIT : natural := 59
    );
    port (
        clk   : in std_logic;
        reset : in std_logic;
        en    : in std_logic;
        tens  : out natural range 0 to 9;
        ones  : out natural range 0 to 9;
        carry : out std_logic
    );
end entity BCD_Counter;

architecture rtl of BCD_Counter is
    signal val : natural range 0 to LIMIT := 0;
begin
    tens <= val / 10;
    ones <= val mod 10;

    process(clk)
    begin
        if rising_edge(clk) then
            carry <= '0';
            if reset = '1' then
                val <= 0;
            elsif en = '1' then
                if val = LIMIT then
                    val <= 0;
                    carry <= '1';
                else
                    val <= val + 1;
                end if;
            end if;
        end if;
    end process;
end architecture rtl;
