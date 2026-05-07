library ieee;
use ieee.std_logic_1164.all;

entity Debouncer is
    generic (
        STABLE_CYCLES : integer := 2_000_000 -- 20ms at 100MHz
    );
    port (
        clk     : in std_logic;
        btn_in  : in std_logic;
        btn_out : out std_logic
    );
end entity Debouncer;

architecture rtl of Debouncer is
    signal sync_0, sync_1 : std_logic := '0';
    signal counter : integer range 0 to STABLE_CYCLES := 0;
    signal state : std_logic := '0';
begin
    btn_out <= state;

    process(clk)
    begin
        if rising_edge(clk) then
            sync_0 <= btn_in;
            sync_1 <= sync_0;

            if sync_1 = state then
                counter <= 0;
            else
                counter <= counter + 1;
                if counter = STABLE_CYCLES - 1 then
                    state <= sync_1;
                    counter <= 0;
                end if;
            end if;
        end if;
    end process;
end architecture rtl;
