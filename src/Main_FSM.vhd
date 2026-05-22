library ieee;
use ieee.std_logic_1164.all;

entity Main_FSM is
    port (
        clk         : in std_logic;
        btn_mode    : in std_logic;
        mode        : out std_logic_vector(1 downto 0) -- 00: NORMAL, 01: SET_TIME, 10: SET_ALARM
    );
end entity Main_FSM;

architecture rtl of Main_FSM is
    signal current_mode : std_logic_vector(1 downto 0) := "00";
    signal btn_prev : std_logic := '0';
begin
    mode <= current_mode;

    process(clk)
    begin
        if rising_edge(clk) then
            -- Edge detection: detect rising edge of btn_mode
            if btn_mode = '1' and btn_prev = '0' then
                if current_mode = "00" then
                    current_mode <= "01";
                elsif current_mode = "01" then
                    current_mode <= "10";
                else
                    current_mode <= "00";
                end if;
            end if;
            btn_prev <= btn_mode;
        end if;
    end process;
end architecture rtl;
