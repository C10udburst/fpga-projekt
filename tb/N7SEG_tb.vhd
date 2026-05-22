library ieee;
use ieee.std_logic_1164.all;

entity N7SEG_tb is
end entity N7SEG_tb;

architecture sim of N7SEG_tb is
    signal n_input   : natural range 0 to 15 := 0;
    signal blank     : std_logic := '0';
    signal seven_seg : std_logic_vector(6 downto 0);

    function expected_seg(n : natural) return std_logic_vector is
    begin
        case n is
            when 0      => return "1000000"; -- 0 active-low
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
    uut: entity work.N7SEG
        port map ( n_input => n_input, blank => blank, seven_seg => seven_seg );

    stim_proc: process
    begin
        -- Test 1: digit mapping, active-low
        blank <= '0';
        n_input <= 0;
        wait for 10 ns;
        assert seven_seg = expected_seg(0)
            report "Digit 0 mapping incorrect"
            severity error;

        n_input <= 1;
        wait for 10 ns;
        assert seven_seg = expected_seg(1)
            report "Digit 1 mapping incorrect"
            severity error;

        n_input <= 2;
        wait for 10 ns;
        assert seven_seg = expected_seg(2)
            report "Digit 2 mapping incorrect"
            severity error;

        n_input <= 8;
        wait for 10 ns;
        assert seven_seg = expected_seg(8)
            report "Digit 8 mapping incorrect"
            severity error;

        n_input <= 9;
        wait for 10 ns;
        assert seven_seg = expected_seg(9)
            report "Digit 9 mapping incorrect"
            severity error;

        -- Test 2: blanking drives all segments off (active-low)
        blank <= '1';
        n_input <= 5;
        wait for 10 ns;
        assert seven_seg = "1111111"
            report "Blanking should drive all segments off"
            severity error;

        report "N7SEG test completed successfully!" severity note;
        wait;
    end process;
end architecture sim;
