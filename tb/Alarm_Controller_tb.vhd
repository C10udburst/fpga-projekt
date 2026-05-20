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

    tick_process: process
    begin
        tick_1Hz <= '0';
        tick_2Hz <= '0';
        wait for 90 ns;
        tick_2Hz <= '1';
        wait for CLK_PERIOD;
        tick_2Hz <= '0';
        tick_1Hz <= '1';
        wait for CLK_PERIOD;
    end process;

    stim_proc: process
    begin
        wait for 50 ns;
        trigger <= '1';
        wait for 20 ns;
        trigger <= '0';
        wait for 200 ns;
        btn_dismiss <= '1';
        wait for 20 ns;
        btn_dismiss <= '0';
        wait;
    end process;
end architecture sim;
