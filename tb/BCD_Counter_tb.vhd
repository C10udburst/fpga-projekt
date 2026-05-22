library ieee;
use ieee.std_logic_1164.all;

entity BCD_Counter_tb is
end entity BCD_Counter_tb;

architecture sim of BCD_Counter_tb is
    signal clk   : std_logic := '0';
    signal reset : std_logic := '0';
    signal en    : std_logic := '0';
    signal tens  : natural range 0 to 9;
    signal ones  : natural range 0 to 9;
    signal carry : std_logic;

    signal hr_reset : std_logic := '0';
    signal hr_en    : std_logic := '0';
    signal hr_tens  : natural range 0 to 9;
    signal hr_ones  : natural range 0 to 9;
    signal hr_carry : std_logic;

    constant CLK_PERIOD : time := 10 ns;
begin
    uut: entity work.BCD_Counter
        generic map ( LIMIT => 59 )
        port map ( clk => clk, reset => reset, en => en, tens => tens, ones => ones, carry => carry );

    hr_uut: entity work.BCD_Counter
        generic map ( LIMIT => 23 )
        port map ( clk => clk, reset => hr_reset, en => hr_en, tens => hr_tens, ones => hr_ones, carry => hr_carry );

    clk_process: process
    begin
        clk <= '0';
        wait for CLK_PERIOD/2;
        clk <= '1';
        wait for CLK_PERIOD/2;
    end process;

    stim_proc: process
    begin
        -- Test 1: Reset should initialize to 0
        reset <= '1';
        wait for 20 ns;
        reset <= '0';
        wait for 10 ns;
        assert tens = 0 and ones = 0
            report "After reset: tens=" & integer'image(tens) & " ones=" & integer'image(ones) & " (expected 0,0)"
            severity error;
        report "Test 1 passed: Reset works correctly" severity note;
        
        -- Test 2: Increment without enable should do nothing
        en <= '0';
        wait for 40 ns;
        assert tens = 0 and ones = 0 report "Without enable, counter should not increment" severity error;
        report "Test 2 passed: Enable control works" severity note;
        
        -- Test 3: Enable and count from 0 to 9
        en <= '1';
        for i in 1 to 9 loop
            wait for CLK_PERIOD;
            assert ones = i and tens = 0
                report "Count " & integer'image(i) & ": tens=" & integer'image(tens) & 
                       " ones=" & integer'image(ones) & " (expected 0," & integer'image(i) & ")"
                severity error;
        end loop;
        report "Test 3 passed: Counting 0-9 works" severity note;
        
        -- Test 4: Continue to 59 and verify tens digit
        for i in 10 to 59 loop
            wait for CLK_PERIOD;
            assert (tens * 10 + ones) = i
                report "Count " & integer'image(i) & ": value=" & integer'image(tens*10+ones) & " (expected " & integer'image(i) & ")"
                severity error;
        end loop;
        report "Test 4 passed: Counting to 59 works" severity note;
        
        -- Test 5: Carry output at overflow
        wait for CLK_PERIOD;
        assert carry = '1' report "Carry should be 1 at overflow" severity error;
        assert tens = 0 and ones = 0 report "Counter should wrap to 0 at overflow" severity error;
        report "Test 5 passed: Overflow and wrap works" severity note;
        
        -- Test 6: Enable can be turned off
        en <= '0';
        wait for CLK_PERIOD;
        assert tens = 0 and ones = 0 report "Counter should remain at 0 when disabled" severity error;
        report "Test 6 passed: Disable works" severity note;
        
        -- Test 7: Hour counter (0-23) wraps correctly
        hr_reset <= '1';
        wait for 2 * CLK_PERIOD;
        hr_reset <= '0';
        hr_en <= '1';
        for i in 1 to 23 loop
            wait for CLK_PERIOD;
            assert (hr_tens * 10 + hr_ones) = i
                report "Hour count " & integer'image(i) & ": value=" & integer'image(hr_tens*10+hr_ones) & " (expected " & integer'image(i) & ")"
                severity error;
        end loop;
        wait for CLK_PERIOD;
        assert hr_carry = '1' report "Hour counter should carry at 23 -> 0" severity error;
        assert hr_tens = 0 and hr_ones = 0 report "Hour counter should wrap to 0" severity error;
        report "Test 7 passed: Hour counter wraps at 23" severity note;

        report "BCD_Counter test completed successfully!" severity note;
        wait;
    end process;
end architecture sim;
