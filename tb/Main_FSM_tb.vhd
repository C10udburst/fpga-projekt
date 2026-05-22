library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_textio.all;
use std.textio.all;

entity Main_FSM_tb is
end entity Main_FSM_tb;

architecture sim of Main_FSM_tb is
    signal clk      : std_logic := '0';
    signal btn_mode : std_logic := '0';
    signal mode     : std_logic_vector(1 downto 0);
    
    function to_string(slv : std_logic_vector) return string is
        variable result : string(1 to slv'length);
        variable index  : integer;
    begin
        index := 1;
        for i in slv'range loop
            case slv(i) is
                when '0' => result(index) := '0';
                when '1' => result(index) := '1';
                when others => result(index) := 'X';
            end case;
            index := index + 1;
        end loop;
        return result;
    end function;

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
        variable test_failed : boolean := false;
    begin
        -- Test 1: Initial mode should be NORMAL (00)
        wait for 20 ns;
        if mode /= "00" then
            report "FAIL: Initial mode should be 00, got " & to_string(mode) severity error;
            test_failed := true;
        else
            report "PASS: Initial mode is NORMAL (00)" severity note;
        end if;
        
        -- Test 2: First button pulse transitions to SET_TIME (01)
        btn_mode <= '1';
        wait for 10 ns;
        btn_mode <= '0';
        wait for 30 ns;
        if mode /= "01" then
            report "FAIL: After first pulse, mode should be 01, got " & to_string(mode) severity error;
            test_failed := true;
        else
            report "PASS: Transition to SET_TIME (01)" severity note;
        end if;
        
        -- Test 3: Second button pulse transitions to SET_ALARM (10)
        btn_mode <= '1';
        wait for 10 ns;
        btn_mode <= '0';
        wait for 30 ns;
        if mode /= "10" then
            report "FAIL: After second pulse, mode should be 10, got " & to_string(mode) severity error;
            test_failed := true;
        else
            report "PASS: Transition to SET_ALARM (10)" severity note;
        end if;
        
        -- Test 4: Third button pulse transitions back to NORMAL (00)
        btn_mode <= '1';
        wait for 10 ns;
        btn_mode <= '0';
        wait for 30 ns;
        if mode /= "00" then
            report "FAIL: After third pulse, mode should be 00, got " & to_string(mode) severity error;
            test_failed := true;
        else
            report "PASS: Transition back to NORMAL (00)" severity note;
        end if;
        
        -- Test 5: Holding button should not cycle multiple times
        btn_mode <= '1';
        wait for 50 ns;
        btn_mode <= '0';
        wait for 20 ns;
        if mode /= "01" then
            report "FAIL: Holding btn_mode should only advance once to 01, got " & to_string(mode) severity error;
            test_failed := true;
        else
            report "PASS: Holding btn_mode advances once" severity note;
        end if;

        -- Test 6: Mode should stay stable without button press
        wait for 100 ns;
        if mode /= "01" then
            report "FAIL: Mode should remain 01, got " & to_string(mode) severity error;
            test_failed := true;
        else
            report "PASS: Mode stable without button press" severity note;
        end if;

        if test_failed then
            report "TESTBENCH FAILED" severity error;
        else
            report "TESTBENCH PASSED" severity note;
        end if;
        
        wait;
    end process;
end architecture sim;
