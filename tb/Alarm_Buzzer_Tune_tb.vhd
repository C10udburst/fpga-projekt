library ieee;
use ieee.std_logic_1164.all;

entity Alarm_Buzzer_Tune_tb is
end entity Alarm_Buzzer_Tune_tb;

architecture sim of Alarm_Buzzer_Tune_tb is
    signal clk          : std_logic := '0';
    signal alarm_active : std_logic := '0';
    signal buzzer       : std_logic;

    constant CLK_PERIOD : time := 10 ns;
    constant CLK_FREQ_HZ : integer := 100_000_000;  -- 100 MHz to match 10 ns period
    constant NOTE_DURATION_MS : integer := 10;
begin
    uut: entity work.Alarm_Buzzer_Tune
        generic map ( CLK_FREQ_HZ => CLK_FREQ_HZ, NOTE_DURATION_MS => NOTE_DURATION_MS )
        port map ( clk => clk, alarm_active => alarm_active, buzzer => buzzer );

    clk_process: process
    begin
        clk <= '0';
        wait for CLK_PERIOD/2;
        clk <= '1';
        wait for CLK_PERIOD/2;
    end process;

    stim_proc: process
        variable toggle_count : integer := 0;
        variable last_buzzer  : std_logic := '0';
    begin
        -- Test 1: Buzzer idle when alarm inactive
        wait for 5 * CLK_PERIOD;
        assert buzzer = '0'
            report "Buzzer should be low when alarm inactive"
            severity error;
        report "Test 1 passed: Buzzer idle when inactive" severity note;

        -- Test 2: Buzzer toggles when alarm active
        alarm_active <= '1';
        last_buzzer := buzzer;
        for i in 1 to 2_000_000 loop  -- Increased to 20ms at 100MHz
            wait for CLK_PERIOD;
            if buzzer /= last_buzzer then
                toggle_count := toggle_count + 1;
                last_buzzer := buzzer;
            end if;
        end loop;

        assert toggle_count > 0
            report "Buzzer should toggle when alarm active"
            severity error;
        report "Test 2 passed: Buzzer toggles when active" severity note;

        -- Test 3: Buzzer stops after alarm inactive
        alarm_active <= '0';
        wait for 5 * CLK_PERIOD;
        assert buzzer = '0'
            report "Buzzer should return low after alarm inactive"
            severity error;
        report "Test 3 passed: Buzzer stops when inactive" severity note;

        report "Alarm_Buzzer_Tune test completed successfully!" severity note;
        wait;
    end process;
end architecture sim;
