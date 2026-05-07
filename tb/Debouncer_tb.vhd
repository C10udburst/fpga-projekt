library ieee;
use ieee.std_logic_1164.all;

entity Debouncer_tb is
end entity Debouncer_tb;

architecture sim of Debouncer_tb is
    signal clk     : std_logic := '0';
    signal btn_in  : std_logic := '0';
    signal btn_out : std_logic;

    constant CLK_PERIOD : time := 10 ns;
begin
    uut: entity work.Debouncer
        generic map ( STABLE_CYCLES => 10 ) -- reduced for sim
        port map ( clk => clk, btn_in => btn_in, btn_out => btn_out );

    clk_process: process
    begin
        clk <= '0';
        wait for CLK_PERIOD/2;
        clk <= '1';
        wait for CLK_PERIOD/2;
    end process;

    stim_proc: process
    begin
        wait for 20 ns;
        -- noisy input
        btn_in <= '1'; wait for 20 ns;
        btn_in <= '0'; wait for 20 ns;
        btn_in <= '1'; wait for 150 ns; -- stable
        btn_in <= '0'; wait for 20 ns;
        wait;
    end process;
end architecture sim;
