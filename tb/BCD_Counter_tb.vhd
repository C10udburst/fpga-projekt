library ieee;
use ieee.std_logic_1164.all;

entity BCD_Counter_tb is
end entity BCD_Counter_tb;

architecture sim of BCD_Counter_tb is
    signal clk   : std_logic := '0';
    signal reset : std_logic := '0';
    signal en    : std_logic := '0';
    signal tens  : natural range 0 to 9;
    signal ones  : natural range 0 to 9;
    signal carry : std_logic;

    constant CLK_PERIOD : time := 10 ns;
begin
    uut: entity work.BCD_Counter
        generic map ( LIMIT => 59 )
        port map ( clk => clk, reset => reset, en => en, tens => tens, ones => ones, carry => carry );

    clk_process: process
    begin
        clk <= '0';
        wait for CLK_PERIOD/2;
        clk <= '1';
        wait for CLK_PERIOD/2;
    end process;

    stim_proc: process
    begin
        reset <= '1';
        wait for 20 ns;
        reset <= '0';
        en <= '1';
        wait for 610 ns; -- Should count up to 60 and wrap
        en <= '0';
        wait;
    end process;
end architecture sim;
