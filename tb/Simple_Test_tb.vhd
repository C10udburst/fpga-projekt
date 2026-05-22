library ieee;
use ieee.std_logic_1164.all;

entity Simple_Test_tb is
end entity Simple_Test_tb;

architecture sim of Simple_Test_tb is
begin
    process
    begin
        report "TEST START" severity note;
        
        -- Simple test
        assert 1 = 1
            report "Basic assertion passed"
            severity note;
        
        report "TEST END - ALL PASSED" severity note;
        wait;
    end process;
end architecture sim;
