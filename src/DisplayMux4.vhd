library ieee;
use ieee.std_logic_1164.all;

entity DisplayMux4 is
    generic (
        CLK_FREQ_HZ : natural := 100_000_000;
        MUX_HZ : natural := 400
    );
    port (
        clk   : in std_logic;
        d3    : in natural range 0 to 9;
        d2    : in natural range 0 to 9;
        d1    : in natural range 0 to 9;
        d0    : in natural range 0 to 9;
        blank : in std_logic_vector(3 downto 0);
        seg   : out std_logic_vector(6 downto 0);
        an    : out std_logic_vector(3 downto 0)
    );
end entity DisplayMux4;

architecture rtl of DisplayMux4 is
    constant MUX_TICKS : natural := CLK_FREQ_HZ / MUX_HZ;
    signal mux_cnt      : natural range 0 to MUX_TICKS - 1 := 0;
    signal digit_select : natural range 0 to 3 := 0;
    signal current_digit: natural range 0 to 9 := 0;
    signal current_blank: std_logic := '0';
begin
    seven_seg_inst: entity work.N7SEG
        port map (
            n_input   => current_digit,
            blank     => current_blank,
            seven_seg => seg
        );

    process(clk)
    begin
        if rising_edge(clk) then
            if mux_cnt = MUX_TICKS - 1 then
                mux_cnt <= 0;
                if digit_select = 3 then
                    digit_select <= 0;
                else
                    digit_select <= digit_select + 1;
                end if;
            else
                mux_cnt <= mux_cnt + 1;
            end if;
        end if;
    end process;

    process(digit_select, d3, d2, d1, d0, blank)
    begin
        case digit_select is
            when 0 =>
                current_digit <= d0;
                current_blank <= blank(0);
                an <= "1110";
            when 1 =>
                current_digit <= d1;
                current_blank <= blank(1);
                an <= "1101";
            when 2 =>
                current_digit <= d2;
                current_blank <= blank(2);
                an <= "1011";
            when others =>
                current_digit <= d3;
                current_blank <= blank(3);
                an <= "0111";
        end case;
    end process;
end architecture rtl;
