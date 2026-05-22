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
        loop
            tick_10Hz <= '0';
            wait for 9 * CLK_PERIOD;
            tick_10Hz <= '1';
            wait for CLK_PERIOD;
        end loop;
    end process;

    stim_proc: process
        variable pulse_detected : boolean := false;
    begin
        -- Test 1: Initial pulse on button press
        wait for 200 ns;
        btn_in <= '1';
        pulse_detected := false;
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

        -- Test 2: Release and ensure no pulse before 0.1s (first tick_10Hz)
        btn_in <= '0';
        wait for 5 * CLK_PERIOD; -- half of 0.1s
        assert btn_pulse = '0'
            report "Should not generate pulse before 0.1s cooldown"
            severity error;
        report "Test 2 passed: Cooldown blocks early pulse" severity note;

        -- Wait for cooldown tick
        wait until tick_10Hz = '1';
        wait for CLK_PERIOD;

        -- Test 3: Press after cooldown should pulse immediately
        btn_in <= '1';
        pulse_detected := false;
        for i in 0 to 5 loop
            wait for CLK_PERIOD;
            if btn_pulse = '1' then
                pulse_detected := true;
            end if;
        end loop;
        assert pulse_detected
            report "Should generate pulse after cooldown"
            severity error;
        report "Test 3 passed: Pulse after cooldown" severity note;

        -- Test 4: Holding button should not pulse faster than 1s
        pulse_detected := false;
        for i in 1 to 9 loop
            wait until tick_10Hz = '1';
            wait for CLK_PERIOD;
            assert btn_pulse = '0'
                report "Should not pulse before 1s while held"
                severity error;
        end loop;

        wait until tick_10Hz = '1';
        wait for CLK_PERIOD;
        assert btn_pulse = '1'
            report "Should pulse at or after 1s while held"
            severity error;
        report "Test 4 passed: Hold repeat interval enforced" severity note;

        btn_in <= '0';
        report "Button_Rate_Limiter test completed successfully!" severity note;
        wait;
    end process;
end architecture sim;
