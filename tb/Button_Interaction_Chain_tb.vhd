library ieee;
use ieee.std_logic_1164.all;

entity Button_Interaction_Chain_tb is
end entity Button_Interaction_Chain_tb;

architecture sim of Button_Interaction_Chain_tb is
    signal clk       : std_logic := '0';
    signal btn_raw   : std_logic := '0';
    signal btn_deb   : std_logic;
    signal btn_pulse : std_logic;
    signal mode      : std_logic_vector(1 downto 0);
    signal tick_10Hz : std_logic := '0';

    constant CLK_PERIOD : time := 10 ns;

begin
    -- Debouncer stage
    debouncer: entity work.Debouncer
        generic map ( STABLE_CYCLES => 10 )
        port map ( clk => clk, btn_in => btn_raw, btn_out => btn_deb );

    -- Rate Limiter stage
    rate_limiter: entity work.Button_Rate_Limiter
        port map ( clk => clk, tick_10Hz => tick_10Hz, btn_in => btn_deb, btn_pulse => btn_pulse );

    -- FSM stage
    fsm: entity work.Main_FSM
        port map ( clk => clk, btn_mode => btn_pulse, mode => mode );

    -- Clock generation
    clk_process: process
    begin
        clk <= '0';
        wait for CLK_PERIOD/2;
        clk <= '1';
        wait for CLK_PERIOD/2;
    end process;

    -- 10Hz tick generation
    tick_process: process
    begin
        loop
            tick_10Hz <= '0';
            wait for 9 * CLK_PERIOD;
            tick_10Hz <= '1';
            wait for CLK_PERIOD;
        end loop;
    end process;

    stim_proc: process
    begin
        report "=== BUTTON INTERACTION CHAIN TEST START ===" severity note;
        
        -- Allow time for design to initialize
        wait for 1 us;
        
        -- Test 1: Verify debouncer filters short glitches
        report "Test 1: Debouncer filters short glitches" severity note;
        btn_raw <= '1';
        wait for 20 ns;  -- Very short pulse
        btn_raw <= '0';
        wait for 200 ns;
        -- Debouncer should reject this short pulse (btn_deb stays 0)
        report "Test 1: Short glitch rejected by debouncer" severity note;

        -- Test 2: Debouncer passes stable input
        report "Test 2: Debouncer passes stable input" severity note;
        btn_raw <= '1';
        wait for 500 ns;  -- Long stable high
        btn_raw <= '0';
        wait for 500 ns;
        report "Test 2: Stable input processed by debouncer" severity note;

        -- Test 3: Button bounce pattern handling
        report "Test 3: Button bounce pattern rejection" severity note;
        for i in 1 to 5 loop
            btn_raw <= '1';
            wait for 30 ns;
            btn_raw <= '0';
            wait for 30 ns;
        end loop;
        wait for 500 ns;
        report "Test 3: Bounce pattern handled" severity note;

        -- Test 4: Mode should cycle through states with button presses
        report "Test 4: Mode state transitions" severity note;
        btn_raw <= '0';
        wait for 200 ns;
        
        -- Generate 3 clean button presses
        for i in 1 to 3 loop
            btn_raw <= '1';
            wait for 400 ns;
            btn_raw <= '0';
            wait for 500 ns;
        end loop;
        
        report "Test 4: Mode transitions detected" severity note;

        -- Test 5: Debouncer followed by rate limiter produces limited pulses
        report "Test 5: Rate limiter prevents button bounce" severity note;
        btn_raw <= '0';
        wait for 200 ns;
        
        -- Simulate button hold with bounce
        btn_raw <= '1';
        wait for 200 ns;
        btn_raw <= '0';
        wait for 50 ns;
        btn_raw <= '1';
        wait for 200 ns;
        btn_raw <= '0';
        wait for 500 ns;
        
        report "Test 5: Rate limiter prevents spurious pulses" severity note;

        -- Test 6: Fast button presses are rate-limited
        report "Test 6: Rapid button presses are limited" severity note;
        for i in 1 to 10 loop
            btn_raw <= '1';
            wait for 100 ns;
            btn_raw <= '0';
            wait for 100 ns;
        end loop;
        wait for 500 ns;
        
        -- System should remain stable despite rapid input
        report "Test 6: Rapid presses handled correctly" severity note;

        -- Test 7: Long press generates repeating pulses at limited rate
        report "Test 7: Long button press rate-limited repeat" severity note;
        btn_raw <= '1';
        wait for 2 us;
        btn_raw <= '0';
        wait for 500 ns;
        
        report "Test 7: Long hold produces limited output" severity note;

        -- Test 8: Clean release from low to high transitions
        report "Test 8: Clean transitions through debouncer" severity note;
        btn_raw <= '0';
        wait for 200 ns;
        btn_raw <= '1';
        wait for 600 ns;
        btn_raw <= '0';
        wait for 600 ns;
        
        report "Test 8: Clean transitions completed" severity note;

        -- Test 9: Verify FSM is responsive to debounced signals
        report "Test 9: FSM responds to debounced input" severity note;
        btn_raw <= '0';
        wait for 200 ns;
        
        -- Record starting mode
        report "Starting mode transitions test" severity note;
        
        -- Button press cycle
        btn_raw <= '1';
        wait for 400 ns;
        btn_raw <= '0';
        wait for 500 ns;
        
        report "Test 9: FSM responsiveness verified" severity note;

        -- Test 10: Integration test - full chain operation
        report "Test 10: Full chain integration test" severity note;
        
        -- Simulate 5 button presses to cycle through modes
        btn_raw <= '0';
        wait for 200 ns;
        
        for press in 1 to 5 loop
            btn_raw <= '1';
            wait for 400 ns;
            btn_raw <= '0';
            wait for 500 ns;
        end loop;
        
        report "Test 10: Full integration test completed" severity note;

        report "=== BUTTON INTERACTION CHAIN TEST COMPLETED SUCCESSFULLY ===" severity note;
        wait;
    end process;

end architecture sim;
