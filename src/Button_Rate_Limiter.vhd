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
    type state_type is (IDLE, WAIT_0_1S, WAIT_1S, HELD);
    signal state : state_type := IDLE;
    signal tick_count : integer range 0 to 10 := 0;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            btn_pulse <= '0';

            case state is
                when IDLE =>
                    if btn_in = '1' then
                        btn_pulse <= '1';
                        state <= WAIT_0_1S;
                        tick_count <= 0;
                    end if;

                when WAIT_0_1S =>
                    if btn_in = '0' then
                        state <= IDLE;
                    elsif tick_10Hz = '1' then
                        state <= WAIT_1S;
                        tick_count <= 0;
                    end if;

                when WAIT_1S =>
                    if btn_in = '0' then
                        state <= IDLE;
                    elsif tick_10Hz = '1' then
                        if tick_count = 8 then -- total 10 ticks = 1s since initial press
                            btn_pulse <= '1';
                            state <= HELD;
                            tick_count <= 0;
                        else
                            tick_count <= tick_count + 1;
                        end if;
                    end if;

                when HELD =>
                    if btn_in = '0' then
                        state <= IDLE;
                    elsif tick_10Hz = '1' then
                        if tick_count = 9 then -- every 1s
                            btn_pulse <= '1';
                            tick_count <= 0;
                        else
                            tick_count <= tick_count + 1;
                        end if;
                    end if;
            end case;
        end if;
    end process;
end architecture rtl;
