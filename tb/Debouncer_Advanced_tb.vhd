library ieee;
use ieee.std_logic_1164.all;

entity Debouncer_Advanced_tb is
end entity Debouncer_Advanced_tb;

architecture sim of Debouncer_Advanced_tb is
    signal clk     : std_logic := '0';
    signal btn_in  : std_logic := '0';
    signal btn_out : std_logic;

    constant CLK_PERIOD : time := 10 ns;
begin
    uut: entity work.Debouncer
        generic map ( STABLE_CYCLES => 10 )
        port map ( clk => clk, btn_in => btn_in, btn_out => btn_out );

    clk_process: process
    begin
        clk <= '0';
        wait for CLK_PERIOD/2;
        clk <= '1';
        wait for CLK_PERIOD/2;
    end process;

    stim_proc: process
    begin
        report "=== DEBOUNCER ADVANCED TEST START ===" severity note;
        
        -- Test 1: Single spike (bounce shorter than stable time)
        -- Simulate 1 clock glitch at '1'
        report "Test 1: Single spike glitch" severity note;
        btn_in <= '1';
        wait for CLK_PERIOD * 2;  -- Only 2 cycles (< 10 stable cycles)
        btn_in <= '0';
        wait for CLK_PERIOD * 20;
        assert btn_out = '0'
            report "Single spike should not pass through debouncer"
            severity error;
        report "Test 1 PASSED: Single spike filtered" severity note;

        -- Test 2: Multiple bounces (simulating mechanical button contact bounce)
        report "Test 2: Multiple bounces pattern" severity note;
        btn_in <= '1';
        wait for CLK_PERIOD * 3;
        btn_in <= '0';
        wait for CLK_PERIOD * 2;
        btn_in <= '1';
        wait for CLK_PERIOD * 4;
        btn_in <= '0';
        wait for CLK_PERIOD * 2;
        btn_in <= '1';
        wait for CLK_PERIOD * 15;  -- Finally stable for > 10 cycles
        assert btn_out = '1'
            report "After stable input, output should follow"
            severity error;
        report "Test 2 PASSED: Bounces filtered, stable input propagated" severity note;

        -- Test 3: Exact boundary test (stabilize after debounce time)
        -- Note: Debouncer has 2-cycle sync delay, so needs 12+ cycles total
        report "Test 3: Boundary condition (debounce completion)" severity note;
        btn_in <= '0';
        wait for CLK_PERIOD * 20;
        btn_in <= '1';
        wait for CLK_PERIOD * 15;  -- 2 sync cycles + 10 stable cycles + margin
        assert btn_out = '1'
            report "Output should transition after debounce period"
            severity error;
        report "Test 3 PASSED: Debounce transition works" severity note;

        -- Test 4: Rapid transitions (state changes within debounce period)
        report "Test 4: Rapid state transitions" severity note;
        btn_in <= '0';
        wait for CLK_PERIOD * 15;
        for i in 1 to 5 loop
            btn_in <= '1';
            wait for CLK_PERIOD * 5;
            btn_in <= '0';
            wait for CLK_PERIOD * 5;
        end loop;
        wait for CLK_PERIOD * 20;
        assert btn_out = '0'
            report "Rapid transitions should not cause spurious state changes"
            severity error;
        report "Test 4 PASSED: Rapid transitions handled correctly" severity note;

        -- Test 5: Very long noise sequence then clean signal
        report "Test 5: Long noise burst followed by clean signal" severity note;
        for i in 1 to 20 loop
            btn_in <= '1';
            wait for CLK_PERIOD * 2;
            btn_in <= '0';
            wait for CLK_PERIOD * 2;
        end loop;
        -- Now send clean stable high
        btn_in <= '1';
        wait for CLK_PERIOD * 15;
        assert btn_out = '1'
            report "After noise, clean signal should propagate"
            severity error;
        report "Test 5 PASSED: Recovery from noise burst" severity note;

        -- Test 6: Slow transitions (but still clean)
        report "Test 6: Slow but clean transitions" severity note;
        btn_in <= '0';
        wait for CLK_PERIOD * 20;
        assert btn_out = '0'
            report "Output should be stable low"
            severity error;
        btn_in <= '1';
        wait for CLK_PERIOD * 20;
        assert btn_out = '1'
            report "Output should transition to stable high"
            severity error;
        report "Test 6 PASSED: Slow clean transitions work" severity note;

        -- Test 7: Transition during debounce window
        report "Test 7: Release during debounce" severity note;
        btn_in <= '0';
        wait for CLK_PERIOD * 20;
        btn_in <= '1';
        wait for CLK_PERIOD * 5;  -- Half way through debounce
        btn_in <= '0';
        wait for CLK_PERIOD * 20;
        assert btn_out = '0'
            report "Transition during debounce should prevent state change"
            severity error;
        report "Test 7 PASSED: Transition during debounce handled" severity note;

        -- Test 8: Alternating single vs multi-cycle patterns
        report "Test 8: Alternating pattern complexity" severity note;
        for i in 1 to 3 loop
            -- Single spike
            btn_in <= '1';
            wait for CLK_PERIOD;
            btn_in <= '0';
            wait for CLK_PERIOD * 5;
            
            -- Multi-spike
            btn_in <= '1';
            wait for CLK_PERIOD * 2;
            btn_in <= '0';
            wait for CLK_PERIOD * 2;
            btn_in <= '1';
            wait for CLK_PERIOD * 15;
            btn_in <= '0';
            wait for CLK_PERIOD * 15;
        end loop;
        assert btn_out = '0'
            report "Complex pattern should not cause erratic output"
            severity error;
        report "Test 8 PASSED: Complex alternating patterns handled" severity note;

        report "=== DEBOUNCER ADVANCED TEST COMPLETED SUCCESSFULLY ===" severity note;
        wait;
    end process;
end architecture sim;
