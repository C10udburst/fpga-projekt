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
    constant CLK_FREQ : integer := 100;  -- For simulation (simplified)
begin
    uut: entity work.Tick_Generator
        generic map ( CLK_FREQ => CLK_FREQ )
        port map ( clk => clk, tick_1Hz => tick_1Hz, tick_2Hz => tick_2Hz, tick_10Hz => tick_10Hz );

    clk_process: process
    begin
        clk <= '0';
        wait for CLK_PERIOD/2;
        clk <= '1';
        wait for CLK_PERIOD/2;
    end process;

    stim_proc: process
        variable tick_1Hz_count  : integer := 0;
        variable tick_2Hz_count  : integer := 0;
        variable tick_10Hz_count : integer := 0;
    begin
        wait for 10 ns;
        
        -- Simulate 1000 clock cycles and count ticks
        for i in 0 to 999 loop
            wait for CLK_PERIOD;
            if tick_1Hz = '1' then
                tick_1Hz_count := tick_1Hz_count + 1;
            end if;
            if tick_2Hz = '1' then
                tick_2Hz_count := tick_2Hz_count + 1;
            end if;
            if tick_10Hz = '1' then
                tick_10Hz_count := tick_10Hz_count + 1;
            end if;
        end loop;
        
        -- Verify tick ratios
        -- With CLK_FREQ=100: tick_1Hz every 100 cycles, tick_2Hz every 50, tick_10Hz every 10
        assert tick_10Hz_count >= 98 and tick_10Hz_count <= 102
            report "tick_10Hz: Expected ~100 ticks in 1000 cycles, got " & integer'image(tick_10Hz_count)
            severity error;
        
        assert tick_2Hz_count >= 18 and tick_2Hz_count <= 22
            report "tick_2Hz: Expected ~20 ticks in 1000 cycles, got " & integer'image(tick_2Hz_count)
            severity error;
        
        assert tick_1Hz_count >= 8 and tick_1Hz_count <= 12
            report "tick_1Hz: Expected ~10 ticks in 1000 cycles, got " & integer'image(tick_1Hz_count)
            severity error;
        
        report "Tick_Generator test completed successfully!" severity note;
        wait;
    end process;
end architecture sim;
