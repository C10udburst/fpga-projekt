library ieee;
use ieee.std_logic_1164.all;

entity Button_Rate_Limiter_tb is
end entity Button_Rate_Limiter_tb;

architecture sim of Button_Rate_Limiter_tb is
    signal clk       : std_logic := '0';
    signal tick_10Hz : std_logic := '0';
    signal btn_in    : std_logic := '0';
    signal btn_pulse : std_logic;

    constant CLK_PERIOD : time := 10 ns;
begin
    uut: entity work.Button_Rate_Limiter
        port map ( clk => clk, tick_10Hz => tick_10Hz, btn_in => btn_in, btn_pulse => btn_pulse );

    clk_process: process
    begin
        clk <= '0';
        wait for CLK_PERIOD/2;
        clk <= '1';
        wait for CLK_PERIOD/2;
    end process;

    tick_process: process
    begin
        tick_10Hz <= '0';
        wait for 99 * CLK_PERIOD;
        tick_10Hz <= '1';
        wait for CLK_PERIOD;
    end process;

    stim_proc: process
        variable pulse_detected : boolean := false;
    begin
        -- Test 1: Initial pulse on button press
        wait for 200 ns;
        btn_in <= '1';
        pulse_detected := false;
        -- Check for pulse in the next few cycles
        for i in 0 to 5 loop
            wait for CLK_PERIOD;
            if btn_pulse = '1' then
                pulse_detected := true;
            end if;
        end loop;
        assert pulse_detected
            report "Should generate immediate pulse on button press"
            severity error;
        report "Test 1 passed: Initial pulse on press" severity note;
        
        -- Test 2: Wait period after first pulse (0.1s = 1 tick_10Hz cycle)
        -- No pulse should be generated immediately after the first one
        wait for 500 ns;  -- Wait half a tick cycle
        assert btn_pulse = '0'
            report "Should not generate pulse during wait period"
            severity error;
        report "Test 2 passed: Wait period enforced after first pulse" severity note;
        
        -- Test 3: Release button should stop generating pulses
        btn_in <= '0';
        wait for 2000 ns;  -- Wait a few tick cycles
        assert btn_pulse = '0'
            report "Should not generate pulse after button release"
            severity error;
        report "Test 3 passed: No pulse after release" severity note;
        
        -- Test 4: Button press again should generate pulse
        btn_in <= '1';
        pulse_detected := false;
        for i in 0 to 5 loop
            wait for CLK_PERIOD;
            if btn_pulse = '1' then
                pulse_detected := true;
            end if;
        end loop;
        assert pulse_detected
            report "Should generate pulse on second button press"
            severity error;
        report "Test 4 passed: Second button press generates pulse" severity note;
        
        report "Button_Rate_Limiter test completed successfully!" severity note;
        wait;
    end process;
end architecture sim;
