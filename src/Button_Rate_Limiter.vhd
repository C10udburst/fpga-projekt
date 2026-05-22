library ieee;
use ieee.std_logic_1164.all;

entity Button_Rate_Limiter is
    port (
        clk        : in std_logic;
        tick_10Hz  : in std_logic;
        btn_in     : in std_logic;
        btn_pulse  : out std_logic
    );
end entity Button_Rate_Limiter;

architecture rtl of Button_Rate_Limiter is
    type state_type is (IDLE, AFTER_PULSE);
    signal state : state_type := IDLE;
    signal tick_count : integer range 0 to 10 := 0; -- ticks since last pulse
begin
    process(clk)
        variable next_count : integer;
    begin
        if rising_edge(clk) then
            btn_pulse <= '0';

            case state is
                when IDLE =>
                    if btn_in = '1' then
                        btn_pulse <= '1';
                        state <= AFTER_PULSE;
                        tick_count <= 0;
                    end if;

                when AFTER_PULSE =>
                    if tick_10Hz = '1' then
                        next_count := tick_count + 1;
                        if next_count > 10 then
                            next_count := 10;
                        end if;

                        if btn_in = '1' then
                            if next_count >= 10 then
                                btn_pulse <= '1';
                                tick_count <= 0;
                            else
                                tick_count <= next_count;
                            end if;
                        else
                            if next_count >= 1 then
                                state <= IDLE;
                                tick_count <= 0;
                            else
                                tick_count <= next_count;
                            end if;
                        end if;
                    end if;
            end case;
        end if;
    end process;
end architecture rtl;
