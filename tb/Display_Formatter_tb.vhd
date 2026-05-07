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
    begin
        tick_2Hz <= '0';
        wait for 90 ns;
        tick_2Hz <= '1';
        wait for CLK_PERIOD;
    end process;

    stim_proc: process
    begin
        wait for 50 ns;
        mode <= "10"; -- SET_ALARM (migotanie aktywne)
        wait for 200 ns;
        mode <= "00"; -- NORMAL
        wait;
    end process;
end architecture sim;
