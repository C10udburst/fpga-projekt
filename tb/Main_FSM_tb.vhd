library ieee;
use ieee.std_logic_1164.all;

entity Main_FSM_tb is
end entity Main_FSM_tb;

architecture sim of Main_FSM_tb is
    signal clk      : std_logic := '0';
    signal btn_mode : std_logic := '0';
    signal mode     : std_logic_vector(1 downto 0);

    constant CLK_PERIOD : time := 10 ns;
begin
    uut: entity work.Main_FSM
        port map ( clk => clk, btn_mode => btn_mode, mode => mode );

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
        btn_mode <= '1'; wait for 10 ns; btn_mode <= '0'; wait for 20 ns;
        btn_mode <= '1'; wait for 10 ns; btn_mode <= '0'; wait for 20 ns;
        btn_mode <= '1'; wait for 10 ns; btn_mode <= '0'; wait for 20 ns;
        wait;
    end process;
end architecture sim;
