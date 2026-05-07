library ieee;
use ieee.std_logic_1164.all;

entity Tick_Generator is
    generic (
        CLK_FREQ : integer := 100_000_000
    );
    port (
        clk       : in std_logic;
        tick_1Hz  : out std_logic;
        tick_2Hz  : out std_logic;
        tick_10Hz : out std_logic
    );
end entity Tick_Generator;

architecture rtl of Tick_Generator is
    signal cnt_1Hz  : integer range 0 to CLK_FREQ := 0;
    signal cnt_2Hz  : integer range 0 to (CLK_FREQ / 2) := 0;
    signal cnt_10Hz : integer range 0 to (CLK_FREQ / 10) := 0;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            tick_1Hz <= '0';
            tick_2Hz <= '0';
            tick_10Hz <= '0';

            if cnt_1Hz = CLK_FREQ - 1 then
                cnt_1Hz <= 0;
                tick_1Hz <= '1';
            else
                cnt_1Hz <= cnt_1Hz + 1;
            end if;

            if cnt_2Hz = (CLK_FREQ / 2) - 1 then
                cnt_2Hz <= 0;
                tick_2Hz <= '1';
            else
                cnt_2Hz <= cnt_2Hz + 1;
            end if;

            if cnt_10Hz = (CLK_FREQ / 10) - 1 then
                cnt_10Hz <= 0;
                tick_10Hz <= '1';
            else
                cnt_10Hz <= cnt_10Hz + 1;
            end if;
        end if;
    end process;
end architecture rtl;
