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
    begin
        wait for 200 ns;
        btn_in <= '1';
        wait for 15000 ns; -- Should trigger initial, wait, then periodic
        btn_in <= '0';
        wait;
    end process;
end architecture sim;
