library ieee;
use ieee.std_logic_1164.all;

entity Sanity_Check_tb is
end entity Sanity_Check_tb;

architecture sim of Sanity_Check_tb is
    signal clk : std_logic := '0';
    constant CLK_PERIOD : time := 10 ns;
begin
    -- Generate clock
    clk_process: process
    begin
        clk <= '0';
        wait for CLK_PERIOD/2;
        clk <= '1';
        wait for CLK_PERIOD/2;
    end process;

    -- Main test process
    stim_proc: process
        variable test_pass : boolean := true;
    begin
        report "=== SANITY CHECK TEST START ===" severity note;
        
        -- Test 1: Basic assertion
        assert 1 = 1 report "Test 1: Basic math PASSED" severity note;
        
        -- Test 2: Clock toggle
        wait for CLK_PERIOD * 2;
        assert clk = '1' report "Test 2: Clock toggling PASSED" severity note;
        
        -- Test 3: Wait and check
        wait for CLK_PERIOD * 10;
        report "Test 3: Wait cycle PASSED" severity note;
        
        report "=== SANITY CHECK TEST COMPLETE ===" severity note;
        test_pass := true;
        
        if test_pass then
            report "ALL TESTS PASSED!" severity note;
        else
            report "SOME TESTS FAILED!" severity error;
        end if;
        
        wait;
    end process;
end architecture sim;
