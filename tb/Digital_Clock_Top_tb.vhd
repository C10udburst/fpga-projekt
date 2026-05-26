library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Digital_Clock_Top_tb is
end entity Digital_Clock_Top_tb;

architecture sim of Digital_Clock_Top_tb is
    signal clk         : std_logic := '0';
    signal btn_mode    : std_logic := '0';
    signal btn_inc_hr  : std_logic := '0';
    signal btn_inc_min : std_logic := '0';
    signal btn_dismiss : std_logic := '0';

    signal seg         : std_logic_vector(6 downto 0);
    signal an          : std_logic_vector(3 downto 0);
    signal led_alarm   : std_logic;
    signal buzzer      : std_logic;

    constant CLK_PERIOD : time := 10 ns;

begin
    uut: entity work.Digital_Clock_Top
        port map (
            clk         => clk,
            btn_mode    => btn_mode,
            btn_inc_hr  => btn_inc_hr,
            btn_inc_min => btn_inc_min,
            btn_dismiss => btn_dismiss,
            seg         => seg,
            an          => an,
            led_alarm   => led_alarm,
            buzzer      => buzzer
        );

    -- Clock generation: 100 MHz
    clk_process: process
    begin
        clk <= '0';
        wait for CLK_PERIOD / 2;
        clk <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    ---------------------------------------------------------------
    -- Functional test: alarm trigger + dismiss at Digital_Clock_Top
    ---------------------------------------------------------------
    -- Strategy (all real timing, no force/release):
    --
    --   1. Set current time to 00:00 (default)
    --   2. Set alarm to 00:01 (SET_ALARM mode)
    --   3. Return to NORMAL mode
    --      - Now time=00:00, alarm=00:01 → trigger='0'
    --      - Alarm_Controller sees trigger='0' → idle_armed='1'
    --   4. Wait for real 1Hz tick to advance time to 00:01
    --      - Now time=00:01, alarm=00:01 → trigger='1'
    --      - Alarm_Controller fires → ALARMING
    --   5. Verify led_alarm is driven (blinking) and buzzer is toggling
    --   6. Press btn_dismiss → verify alarm deactivates (led_alarm and buzzer go low)
    --
    -- Timing: 1 minute tick = 1 sec sim time (100M cycles @ 10ns)
    --         Debounce = 20ms sim time  (2M cycles @ 10ns)
    --         Total sim time ≈ 2-3 seconds
    ---------------------------------------------------------------
    stim_proc: process
        variable buzzer_start : std_logic;
        variable timeout      : integer;
        variable led_detected_high : boolean := false;
    begin
        ------------------------------------------------------------------
        -- Phase 0: Let the design settle after initialisation
        ------------------------------------------------------------------
        wait for 100 ns;
        report "Phase 0: Initialised" severity note;

        ------------------------------------------------------------------
        -- Phase 1: Enter SET_ALARM mode and set alarm to 00:01
        ------------------------------------------------------------------
        -- Press btn_mode twice: NORMAL → SET_TIME → SET_ALARM
        btn_mode <= '1';
        wait for 30 ms;
        btn_mode <= '0';
        wait for 30 ms;

        btn_mode <= '1';
        wait for 30 ms;
        btn_mode <= '0';
        wait for 30 ms;
        wait for 100 ns;
        report "Phase 1a: Now in SET_ALARM mode" severity note;

        -- Press btn_inc_min once → alarm minute units = 1
        btn_inc_min <= '1';
        wait for 30 ms;
        btn_inc_min <= '0';
        wait for 30 ms;
        wait for 100 ns;
        report "Phase 1b: Alarm set to 00:01" severity note;

        ------------------------------------------------------------------
        -- Phase 2: Return to NORMAL mode
        ------------------------------------------------------------------
        -- Press btn_mode → NORMAL (mode = "00")
        btn_mode <= '1';
        wait for 30 ms;
        btn_mode <= '0';
        wait for 30 ms;
        wait for 100 ns;
        report "Phase 2: Back to NORMAL mode" severity note;

        -- At this point: time=00:00, alarm=00:01
        -- trigger = '0' (time != alarm)
        -- Alarm_Controller: idle_armed will be set to '1'

        ------------------------------------------------------------------
        -- Phase 3: Wait for time to advance to 00:01 (1 minute tick)
        ------------------------------------------------------------------
        -- The Tick_Generator produces a 1Hz tick (1 pulse per second).
        -- The minute counter increments on that tick.
        -- 1 second = 100M cycles × 10ns.
        report "Phase 3: Waiting for 1Hz tick to advance time..." severity note;
        wait for 1500 ms;  -- wait 1.5 seconds to be safe
        report "Phase 3: Time should now be 00:01" severity note;

        -- Now time=00:01, alarm=00:01 → trigger='1'
        -- Alarm_Controller should transition to ALARMING
        wait for 10 * CLK_PERIOD;

        ------------------------------------------------------------------
        -- Phase 4: Verify alarm is active
        ------------------------------------------------------------------

        -- Verify buzzer is toggling (not permanently '0')
        buzzer_start := buzzer;
        timeout      := 500;
        while buzzer = buzzer_start and timeout > 0 loop
            wait for CLK_PERIOD;
            timeout := timeout - 1;
        end loop;
        assert timeout > 0
            report "FAIL: Buzzer output did not toggle within timeout (alarm failed to trigger)"
            severity error;

        -- Since alarm is active, let's wait a bit and verify led_alarm goes high at some point
        -- (led_alarm is controlled by tick_2Hz so it blinks at 2Hz frequency, i.e., 250ms high, 250ms low).
        -- We will sample it over 300ms to detect at least one high state.
        for i in 1 to 30 loop
            if led_alarm = '1' then
                led_detected_high := true;
            end if;
            wait for 10 ms;
        end loop;

        assert led_detected_high = true
            report "FAIL: led_alarm did not blink high during alarm activation"
            severity error;

        report "Phase 4: Alarm trigger verified successfully (Buzzer and LED blink confirmed)" severity note;

        ------------------------------------------------------------------
        -- Phase 5: Dismiss the alarm
        ------------------------------------------------------------------
        btn_dismiss <= '1';
        wait for 30 ms;
        btn_dismiss <= '0';
        wait for 30 ms;

        -- Wait for the Alarm_Controller to transition back to IDLE
        wait for 10 * CLK_PERIOD;

        -- ASSERT: led_alarm must be '0' (alarm deactivated)
        assert led_alarm = '0'
            report "FAIL: led_alarm should be '0' after dismiss"
            severity error;

        -- ASSERT: buzzer must be '0' (alarm deactivated)
        assert buzzer = '0'
            report "FAIL: buzzer should be '0' after dismiss"
            severity error;

        report "Phase 5: Alarm dismiss verified successfully" severity note;

        ------------------------------------------------------------------
        -- Summary
        ------------------------------------------------------------------
        report "========================================" severity note;
        report "  Digital_Clock_Top FUNCTIONAL TEST PASSED" severity note;
        report "========================================" severity note;

        wait;
    end process;
end architecture sim;
