library ieee;
use ieee.std_logic_1164.all;

entity Debouncer_tb is
end entity Debouncer_tb;

architecture sim of Debouncer_tb is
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
        -- Test 1: Initial state should be stable
        wait for 20 ns;
        assert btn_out = '0' report "Initial state should be 0" severity error;
        report "Test 1 passed: Initial state is 0" severity note;
        
        -- Test 2: Noisy input (should not pass through immediately)
        btn_in <= '1';
        wait for 20 ns;
        assert btn_out = '0' report "Noisy input should not cause immediate state change" severity error;
        report "Test 2 passed: Noisy input blocked" severity note;
        
        -- Test 3: Return to 0 before stabilizing
        btn_in <= '0';
        wait for 20 ns;
        assert btn_out = '0' report "After noise, output should remain 0" severity error;
        report "Test 3 passed: State remains 0" severity note;
        
        -- Test 4: Stable input should eventually propagate
        btn_in <= '1';
        wait for 150 ns;  -- Much longer than STABLE_CYCLES = 10
        assert btn_out = '1' report "Stable input should eventually propagate after STABLE_CYCLES" severity error;
        report "Test 4 passed: Stable input propagates" severity note;
        
        -- Test 5: Return to 0 with stable input
        btn_in <= '0';
        wait for 150 ns;
        assert btn_out = '0' report "Debounced state should return to 0" severity error;
        report "Test 5 passed: State returns to 0" severity note;
        
        report "Debouncer test completed successfully!" severity note;
        wait;
    end process;
end architecture sim;
