library ieee;
use ieee.std_logic_1164.all;

entity DisplayMux4_tb is
end entity DisplayMux4_tb;

architecture sim of DisplayMux4_tb is
    signal clk   : std_logic := '0';
    signal d3    : natural range 0 to 9 := 1;
    signal d2    : natural range 0 to 9 := 2;
    signal d1    : natural range 0 to 9 := 3;
    signal d0    : natural range 0 to 9 := 4;
    signal blank : std_logic_vector(3 downto 0) := "0100"; -- blank digit 2
    signal seg   : std_logic_vector(6 downto 0);
    signal an    : std_logic_vector(3 downto 0);

    constant CLK_PERIOD : time := 10 ns;
    constant CLK_FREQ_HZ : natural := 100;
    constant MUX_HZ : natural := 25; -- 4 cycles per digit

    function expected_seg(n : natural) return std_logic_vector is
    begin
        case n is
            when 0      => return "1000000";
            when 1      => return "1111001";
            when 2      => return "0100100";
            when 3      => return "0110000";
            when 4      => return "0011001";
            when 5      => return "0010010";
            when 6      => return "0000010";
            when 7      => return "1111000";
            when 8      => return "0000000";
            when 9      => return "0010000";
            when others => return "1111111";
        end case;
    end function;
begin
    uut: entity work.DisplayMux4
        generic map ( CLK_FREQ_HZ => CLK_FREQ_HZ, MUX_HZ => MUX_HZ )
        port map ( clk => clk, d3 => d3, d2 => d2, d1 => d1, d0 => d0, blank => blank, seg => seg, an => an );

    clk_process: process
    begin
        clk <= '0';
        wait for CLK_PERIOD/2;
        clk <= '1';
        wait for CLK_PERIOD/2;
    end process;

    stim_proc: process
    begin
        -- Digit 0
        wait until an = "1110";
        wait for CLK_PERIOD/2;
        assert seg = expected_seg(4)
            report "Digit 0 (d0) mapping incorrect"
            severity error;

        -- Digit 1
        wait until an = "1101";
        wait for CLK_PERIOD/2;
        assert seg = expected_seg(3)
            report "Digit 1 (d1) mapping incorrect"
            severity error;

        -- Digit 2 (blanked)
        wait until an = "1011";
        wait for CLK_PERIOD/2;
        assert seg = "1111111"
            report "Digit 2 should be blanked"
            severity error;

        -- Digit 3
        wait until an = "0111";
        wait for CLK_PERIOD/2;
        assert seg = expected_seg(1)
            report "Digit 3 (d3) mapping incorrect"
            severity error;

        report "DisplayMux4 test completed successfully!" severity note;
        wait;
    end process;
end architecture sim;
