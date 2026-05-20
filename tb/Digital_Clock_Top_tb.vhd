library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Digital_Clock_Top_tb is
end entity Digital_Clock_Top_tb;

architecture sim of Digital_Clock_Top_tb is
    signal clk         : std_logic := '0';
    signal btn_mode    : std_logic := '0';
    signal btn_inc_hr  : std_logic := '0';
    signal btn_inc_min : std_logic := '0';
    signal btn_dismiss : std_logic := '0';
    
    signal seg         : std_logic_vector(6 downto 0);
    signal an          : std_logic_vector(3 downto 0);
    signal led_alarm   : std_logic;
    signal buzzer      : std_logic;

    constant CLK_PERIOD : time := 10 ns; -- 100 MHz
begin
    uut: entity work.Digital_Clock_Top
        port map (
            clk         => clk,
            btn_mode    => btn_mode,
            btn_inc_hr  => btn_inc_hr,
            btn_inc_min => btn_inc_min,
            btn_dismiss => btn_dismiss,
            seg         => seg,
            an          => an,
            led_alarm   => led_alarm,
            buzzer      => buzzer
        );

    -- Clock generation
    clk_process: process
    begin
        clk <= '0';
        wait for CLK_PERIOD / 2;
        clk <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    -- Stimulus process
    stim_proc: process
    begin
        -- Initialize Inputs
        btn_mode <= '0';
        btn_inc_hr <= '0';
        btn_inc_min <= '0';
        btn_dismiss <= '0';

        -- Wait a bit for initialization
        wait for 100 ns;

        -- UWAGA: Moduł Debouncer potrzebuje aż 20 ms, aby przycisk został uznany za wciśnięty!
        -- Poniższe symulowanie przycisku trwa 30 ms (aby przejść przez Debouncer).
        -- Pełna symulacja zegara w czasie rzeczywistym jest bardzo długa (wiele cykli),
        -- więc zobaczysz tutaj tylko krótki impuls testowy.
        
        btn_mode <= '1';
        wait for 30 ms; -- wciskamy na 30 ms
        btn_mode <= '0';
        wait for 30 ms;
        
        wait;
    end process;
end architecture sim;
