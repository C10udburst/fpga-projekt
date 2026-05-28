library ieee;
use ieee.std_logic_1164.all;

entity Alarm_Controller is
    port (
        clk         : in std_logic;
        tick_1Hz    : in std_logic;
        tick_2Hz    : in std_logic;
        trigger     : in std_logic;
        btn_dismiss : in std_logic;
        led_blink   : out std_logic;
        alarm_active: out std_logic
    );
end entity Alarm_Controller;

architecture rtl of Alarm_Controller is
    type state_type is (IDLE, ALARMING);
    signal state : state_type := IDLE;
    signal idle_armed : std_logic := '0';
    signal duration : integer range 0 to 60 := 0; -- 60 seconds
    signal blink_ff : std_logic := '0';
begin
    process(clk)
    begin
        if rising_edge(clk) then
            case state is
                when IDLE =>
                    led_blink <= '0';
                    alarm_active <= '0';
                    blink_ff <= '0';

                    if trigger = '0' then
                        idle_armed <= '1';
                    elsif trigger = '1' and idle_armed = '1' then
                        state <= ALARMING;
                        duration <= 0;
                        idle_armed <= '0';
                    end if;

                when ALARMING =>
                    --led_blink <= tick_2Hz;
                    alarm_active <= '1';
                    idle_armed <= '0';
                    
                    if tick_2Hz = '1' then
                       blink_ff <= not blink_ff;
                    end if;
                    led_blink <= blink_ff; 

                    if btn_dismiss = '1' then
                        state <= IDLE;
                    elsif tick_1Hz = '1' then
                        if duration = 59 then
                            state <= IDLE;
                        else
                            duration <= duration + 1;
                        end if;
                    end if;
            end case;
        end if;
    end process;
end architecture rtl;
