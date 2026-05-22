library ieee;
use ieee.std_logic_1164.all;

entity Display_Formatter_tb is
end entity Display_Formatter_tb;

architecture sim of Display_Formatter_tb is
    signal clk         : std_logic := '0';
    signal mode        : std_logic_vector(1 downto 0) := "00";
    signal tick_2Hz    : std_logic := '0';

    signal time_hr_t   : natural range 0 to 9 := 1;
    signal time_hr_u   : natural range 0 to 9 := 2;
    signal time_min_t  : natural range 0 to 9 := 3;
    signal time_min_u  : natural range 0 to 9 := 4;

    signal alm_hr_t    : natural range 0 to 9 := 5;
    signal alm_hr_u    : natural range 0 to 9 := 6;
    signal alm_min_t   : natural range 0 to 9 := 7;
    signal alm_min_u   : natural range 0 to 9 := 8;

    signal d3, d2, d1, d0 : natural range 0 to 9;
    signal blank : std_logic_vector(3 downto 0);

    constant CLK_PERIOD : time := 10 ns;
begin
    uut: entity work.Display_Formatter
        port map (
            clk => clk, mode => mode, tick_2Hz => tick_2Hz,
            time_hr_t => time_hr_t, time_hr_u => time_hr_u, time_min_t => time_min_t, time_min_u => time_min_u,
            alm_hr_t => alm_hr_t, alm_hr_u => alm_hr_u, alm_min_t => alm_min_t, alm_min_u => alm_min_u,
            d3 => d3, d2 => d2, d1 => d1, d0 => d0, blank => blank
        );

    clk_process: process
    begin
        clk <= '0';
        wait for CLK_PERIOD/2;
        clk <= '1';
        wait for CLK_PERIOD/2;
    end process;

    tick_process: process
        variable cnt : integer := 0;
    begin
        wait until rising_edge(clk);
        if cnt = 4 then
            tick_2Hz <= '1';
            cnt := 0;
        else
            tick_2Hz <= '0';
            cnt := cnt + 1;
        end if;
    end process;

    stim_proc: process
        variable initial_blank : std_logic_vector(3 downto 0);
        variable saw_toggle : boolean;
        variable saw_return : boolean;
    begin
        -- Test 1: NORMAL mode (00) should display time
        mode <= "00";
        wait for 2 * CLK_PERIOD;
        assert d3 = 1 and d2 = 2 and d1 = 3 and d0 = 4
            report "NORMAL mode should display time"
            severity error;
        assert blank = "0000"
            report "NORMAL mode should not blank display"
            severity error;
        report "Test 1 passed: NORMAL mode displays time" severity note;

        -- Test 2: SET_TIME mode (01) should display time without blinking
        mode <= "01";
        wait for 2 * CLK_PERIOD;
        assert d3 = 1 and d2 = 2 and d1 = 3 and d0 = 4
            report "SET_TIME mode should display time"
            severity error;
        assert blank = "0000"
            report "SET_TIME mode should not blank display"
            severity error;
        report "Test 2 passed: SET_TIME mode displays time" severity note;

        -- Test 3: SET_ALARM mode (10) should display alarm time and blink
        wait until tick_2Hz = '0';
        wait for CLK_PERIOD;
        mode <= "10";
        wait for 2 * CLK_PERIOD;
        assert d3 = 5 and d2 = 6 and d1 = 7 and d0 = 8
            report "SET_ALARM mode should display alarm time"
            severity error;
        assert blank = "0000"
            report "SET_ALARM initial should show display (not blank)"
            severity error;
        report "Test 3 passed: SET_ALARM mode displays alarm time initially" severity note;

        -- Test 4-5: In SET_ALARM, blank should toggle between visible and blank
        -- Track toggles over several clock cycles.
        initial_blank := blank;
        saw_toggle := false;
        saw_return := false;
        for i in 1 to 20 loop
            wait until rising_edge(clk);
            if blank /= initial_blank then
                saw_toggle := true;
            elsif saw_toggle and blank = initial_blank then
                saw_return := true;
            end if;
        end loop;

        assert saw_toggle
            report "SET_ALARM should toggle blanking"
            severity error;
        assert saw_return
            report "SET_ALARM should return to original blanking"
            severity error;
        report "Test 4-5 passed: SET_ALARM blink toggles" severity note;

        report "Display_Formatter test completed successfully!" severity note;
        wait;
    end process;
end architecture sim;
