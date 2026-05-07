library ieee;
use ieee.std_logic_1164.all;

entity Tick_Generator_tb is
end entity Tick_Generator_tb;

architecture sim of Tick_Generator_tb is
    signal clk       : std_logic := '0';
    signal tick_1Hz  : std_logic;
    signal tick_2Hz  : std_logic;
    signal tick_10Hz : std_logic;

    constant CLK_PERIOD : time := 10 ns;
begin
    uut: entity work.Tick_Generator
        generic map ( CLK_FREQ => 100 )
        port map ( clk => clk, tick_1Hz => tick_1Hz, tick_2Hz => tick_2Hz, tick_10Hz => tick_10Hz );

    clk_process: process
    begin
        clk <= '0';
        wait for CLK_PERIOD/2;
        clk <= '1';
        wait for CLK_PERIOD/2;
    end process;

    stim_proc: process
    begin
        wait for 2000 ns;
        wait;
    end process;
end architecture sim;
