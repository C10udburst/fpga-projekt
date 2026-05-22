library ieee;
use ieee.std_logic_1164.all;

entity Display_Formatter is
    port (
        clk         : in std_logic;
        mode        : in std_logic_vector(1 downto 0); -- 00: NORMAL, 01: SET_TIME, 10: SET_ALARM
        tick_2Hz    : in std_logic;
        
        time_hr_t   : in natural range 0 to 9;
        time_hr_u   : in natural range 0 to 9;
        time_min_t  : in natural range 0 to 9;
        time_min_u  : in natural range 0 to 9;
        
        alm_hr_t    : in natural range 0 to 9;
        alm_hr_u    : in natural range 0 to 9;
        alm_min_t   : in natural range 0 to 9;
        alm_min_u   : in natural range 0 to 9;
        
        d3 : out natural range 0 to 9;
        d2 : out natural range 0 to 9;
        d1 : out natural range 0 to 9;
        d0 : out natural range 0 to 9;
        blank : out std_logic_vector(3 downto 0)
    );
end entity Display_Formatter;

architecture rtl of Display_Formatter is
    signal blink_state : std_logic := '0';
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if mode = "10" then -- SET_ALARM
                d3 <= alm_hr_t;
                d2 <= alm_hr_u;
                d1 <= alm_min_t;
                d0 <= alm_min_u;
                
                -- Toggle blink state on tick_2Hz
                if tick_2Hz = '1' then
                    blink_state <= not blink_state;
                end if;
                
                if blink_state = '1' then
                    blank <= "1111";
                else
                    blank <= "0000";
                end if;
            else -- NORMAL or SET_TIME
                d3 <= time_hr_t;
                d2 <= time_hr_u;
                d1 <= time_min_t;
                d0 <= time_min_u;
                blank <= "0000";
                -- Reset blink_state when exiting SET_ALARM mode
                blink_state <= '0';
            end if;
        end if;
    end process;
end architecture rtl;
