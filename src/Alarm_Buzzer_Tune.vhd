library ieee;
use ieee.std_logic_1164.all;

entity Alarm_Buzzer_Tune is
    generic (
        CLK_FREQ_HZ      : integer := 100_000_000;
        NOTE_DURATION_MS : integer := 250
    );
    port (
        clk          : in std_logic;
        alarm_active : in std_logic;
        buzzer       : out std_logic
    );
end entity Alarm_Buzzer_Tune;

architecture rtl of Alarm_Buzzer_Tune is
    function note_freq_hz(step : integer) return integer is
    begin
        case step is
            when 0 => return 523; -- C5
            when 1 => return 659; -- E5
            when 2 => return 784; -- G5
            when 3 => return 880; -- A5
            when 4 => return 784; -- G5
            when 5 => return 659; -- E5
            when 6 => return 523; -- C5
            when others => return 392; -- G4
        end case;
    end function;

    function half_period_cycles(step : integer) return integer is
        variable f : integer;
    begin
        f := note_freq_hz(step);
        if f <= 0 then
            return 1;
        end if;
        return CLK_FREQ_HZ / (2 * f);
    end function;

    constant NOTE_CYCLES : integer := (CLK_FREQ_HZ / 1000) * NOTE_DURATION_MS;

    signal step_idx      : integer range 0 to 7 := 0;
    signal note_cnt      : integer range 0 to NOTE_CYCLES := 0;
    signal toggle_cnt    : integer range 0 to CLK_FREQ_HZ := 0;
    signal buzzer_reg    : std_logic := '0';
begin
    buzzer <= buzzer_reg;

    process(clk)
        variable hp : integer;
    begin
        if rising_edge(clk) then
            if alarm_active = '0' then
                step_idx <= 0;
                note_cnt <= 0;
                toggle_cnt <= 0;
                buzzer_reg <= '0';
            else
                if note_cnt = NOTE_CYCLES - 1 then
                    note_cnt <= 0;
                    if step_idx = 7 then
                        step_idx <= 0;
                    else
                        step_idx <= step_idx + 1;
                    end if;
                else
                    note_cnt <= note_cnt + 1;
                end if;

                hp := half_period_cycles(step_idx);
                if hp < 1 then
                    hp := 1;
                end if;

                if toggle_cnt >= hp - 1 then
                    toggle_cnt <= 0;
                    buzzer_reg <= not buzzer_reg;
                else
                    toggle_cnt <= toggle_cnt + 1;
                end if;
            end if;
        end if;
    end process;
end architecture rtl;
