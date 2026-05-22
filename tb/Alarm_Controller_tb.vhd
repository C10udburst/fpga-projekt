library ieee;
use ieee.std_logic_1164.all;

entity Alarm_Controller_tb is
end entity Alarm_Controller_tb;

architecture sim of Alarm_Controller_tb is
    signal clk         : std_logic := '0';
    signal tick_1Hz    : std_logic := '0';
    signal tick_2Hz    : std_logic := '0';
    signal trigger     : std_logic := '0';
    signal btn_dismiss : std_logic := '0';
    signal led_blink   : std_logic;
    signal alarm_active: std_logic;

    constant CLK_PERIOD : time := 10 ns;
begin
    uut: entity work.Alarm_Controller
        port map ( clk => clk, tick_1Hz => tick_1Hz, tick_2Hz => tick_2Hz, trigger => trigger, btn_dismiss => btn_dismiss, led_blink => led_blink, alarm_active => alarm_active );

    clk_process: process
    begin
        clk <= '0';
        wait for CLK_PERIOD/2;
        clk <= '1';
        wait for CLK_PERIOD/2;
    end process;

    tick_1Hz_process: process
    begin
        loop
            tick_1Hz <= '0';
            wait for 9 * CLK_PERIOD;
            tick_1Hz <= '1';
            wait for CLK_PERIOD;
        end loop;
    end process;

    tick_2Hz_process: process
    begin
        loop
            tick_2Hz <= '0';
            wait for 4 * CLK_PERIOD;
            tick_2Hz <= '1';
            wait for CLK_PERIOD;
        end loop;
    end process;

    stim_proc: process
    begin
        -- Test 1: Initial state should be IDLE
        wait for 2 * CLK_PERIOD;
        assert led_blink = '0'
            report "Initial LED should be off"
            severity error;
        assert alarm_active = '0'
            report "Initial alarm_active should be 0"
            severity error;
        report "Test 1 passed: Initial state is IDLE" severity note;

        -- Test 2: Trigger should activate alarm
        trigger <= '1';
        wait for CLK_PERIOD;
        trigger <= '0';
        wait for 2 * CLK_PERIOD;
        assert alarm_active = '1'
            report "alarm_active should be 1 after trigger"
            severity error;
        report "Test 2 passed: Trigger activates alarm" severity note;

        -- Test 3: LED should blink with tick_2Hz while alarming
        wait until tick_2Hz = '1';
        wait for CLK_PERIOD;
        assert led_blink = '1'
            report "LED should follow tick_2Hz while alarming"
            severity error;
        wait until tick_2Hz = '0';
        wait for CLK_PERIOD;
        assert led_blink = '0'
            report "LED should turn off when tick_2Hz is low"
            severity error;
        report "Test 3 passed: LED blinks with tick_2Hz" severity note;

        -- Test 4: Dismiss button should stop alarm
        btn_dismiss <= '1';
        wait for CLK_PERIOD;
        btn_dismiss <= '0';
        wait for 2 * CLK_PERIOD;
        assert alarm_active = '0'
            report "alarm_active should be 0 after dismiss"
            severity error;
        assert led_blink = '0'
            report "LED should be off after dismiss"
            severity error;
        report "Test 4 passed: Dismiss button stops alarm" severity note;

        -- Test 5: No retrigger while trigger is held high
        trigger <= '1';
        wait for CLK_PERIOD;
        trigger <= '0';
        wait for 2 * CLK_PERIOD;
        assert alarm_active = '1' report "Alarm should be active" severity error;

        btn_dismiss <= '1';
        wait for CLK_PERIOD;
        btn_dismiss <= '0';
        trigger <= '1';
        wait for 5 * CLK_PERIOD;
        assert alarm_active = '0'
            report "Alarm should not retrigger while trigger is held high"
            severity error;
        trigger <= '0';
        wait for 2 * CLK_PERIOD;
        trigger <= '1';
        wait for CLK_PERIOD;
        trigger <= '0';
        wait for 2 * CLK_PERIOD;
        assert alarm_active = '1'
            report "Alarm should retrigger after trigger edge"
            severity error;
        report "Test 5 passed: Trigger edge required" severity note;

        -- Test 6: Auto-timeout after 60 seconds
        for i in 1 to 60 loop
            wait until tick_1Hz = '1';
            wait for CLK_PERIOD;
        end loop;

        wait for 2 * CLK_PERIOD;
        assert alarm_active = '0'
            report "Alarm should auto-timeout after 60 seconds"
            severity error;
        report "Test 6 passed: Auto-timeout works" severity note;

        report "Alarm_Controller test completed successfully!" severity note;
        wait;
    end process;
end architecture sim;
