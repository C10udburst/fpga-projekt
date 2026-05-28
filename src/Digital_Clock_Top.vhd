library ieee;
use ieee.std_logic_1164.all;

entity Digital_Clock_Top is
    port (
        clk         : in std_logic;
        btn_mode    : in std_logic;
        btn_inc_hr  : in std_logic;
        btn_inc_min : in std_logic;
        btn_dismiss : in std_logic;
        seg         : out std_logic_vector(6 downto 0);
        an          : out std_logic_vector(3 downto 0);
        led_alarm   : out std_logic;
        led_alarm_status : out std_logic;
        led_alarm_trigger : out std_logic;
        buzzer      : out std_logic
    );
end entity Digital_Clock_Top;

architecture rtl of Digital_Clock_Top is
    signal tick_1Hz, tick_2Hz, tick_10Hz : std_logic;
    
    signal db_mode, db_inc_hr, db_inc_min, db_dismiss : std_logic;
    signal pulse_mode, pulse_inc_hr, pulse_inc_min : std_logic;
    
    signal mode : std_logic_vector(1 downto 0);
    
    signal time_hr_t, time_hr_u, time_min_t, time_min_u : natural range 0 to 9;
    signal alm_hr_t, alm_hr_u, alm_min_t, alm_min_u : natural range 0 to 9;
    
    signal en_time_min, en_time_hr : std_logic;
    signal en_alm_min, en_alm_hr : std_logic;
    signal carry_time_min, carry_alm_min : std_logic;
    signal carry_time_hr, carry_alm_hr : std_logic; -- unused but required for mapping
    
    signal trigger, alarm_active : std_logic;
    signal d3, d2, d1, d0 : natural range 0 to 9;
    signal blank : std_logic_vector(3 downto 0);
    
    -- Enable Logic for Counters
    signal tick_min : std_logic := '0';
    
    ---
    ---signal buzzer : std_logic;
begin
    -- 1. Tick Generator
    tick_gen_inst : entity work.Tick_Generator
        port map ( clk => clk, tick_1Hz => tick_1Hz, tick_2Hz => tick_2Hz, tick_10Hz => tick_10Hz );

    -- 2. Input Handling
    deb_mode : entity work.Debouncer port map ( clk => clk, btn_in => btn_mode, btn_out => db_mode );
    lim_mode : entity work.Button_Rate_Limiter port map ( clk => clk, tick_10Hz => tick_10Hz, btn_in => db_mode, btn_pulse => pulse_mode );

    deb_hr : entity work.Debouncer port map ( clk => clk, btn_in => btn_inc_hr, btn_out => db_inc_hr );
    lim_hr : entity work.Button_Rate_Limiter port map ( clk => clk, tick_10Hz => tick_10Hz, btn_in => db_inc_hr, btn_pulse => pulse_inc_hr );

    deb_min : entity work.Debouncer port map ( clk => clk, btn_in => btn_inc_min, btn_out => db_inc_min );
    lim_min : entity work.Button_Rate_Limiter port map ( clk => clk, tick_10Hz => tick_10Hz, btn_in => db_inc_min, btn_pulse => pulse_inc_min );

    deb_dismiss : entity work.Debouncer port map ( clk => clk, btn_in => btn_dismiss, btn_out => db_dismiss );

    -- 3. Control & Logic FSM
    fsm_inst : entity work.Main_FSM port map ( clk => clk, btn_mode => pulse_mode, mode => mode );

    process(mode, pulse_inc_min, pulse_inc_hr, tick_min, carry_time_min)
    begin
        en_time_min <= '0';
        en_time_hr <= '0';
        en_alm_min <= '0';
        en_alm_hr <= '0';
        
        if mode = "00" then -- NORMAL TIME
            en_time_min <= tick_min;
            en_time_hr <= carry_time_min;
        elsif mode = "01" then -- SET TIME
            en_time_min <= pulse_inc_min;
            en_time_hr <= pulse_inc_hr;
        elsif mode = "10" then -- SET ALARM
            en_alm_min <= pulse_inc_min;
            en_alm_hr <= pulse_inc_hr;
        end if;
    end process;
    
    -- Real seconds counter (0 to 59)
    process(clk)
        variable sec_count : integer range 0 to 59 := 0;
    begin
        if rising_edge(clk) then
            tick_min <= '0';
            if mode = "00" and tick_1Hz = '1' then
                if sec_count = 59 then
                    sec_count := 0;
                    tick_min <= '1';
                else
                    sec_count := sec_count + 1;
                end if;
            end if;
        end if;
    end process;

    -- 4. Timekeeping
    min_counter : entity work.BCD_Counter generic map(LIMIT => 59)
        port map ( clk => clk, reset => '0', en => en_time_min, tens => time_min_t, ones => time_min_u, carry => carry_time_min );

    hr_counter : entity work.BCD_Counter generic map(LIMIT => 23)
        port map ( clk => clk, reset => '0', en => en_time_hr, tens => time_hr_t, ones => time_hr_u, carry => carry_time_hr );

    alm_min_counter : entity work.BCD_Counter generic map(LIMIT => 59)
        port map ( clk => clk, reset => '0', en => en_alm_min, tens => alm_min_t, ones => alm_min_u, carry => carry_alm_min );

    alm_hr_counter : entity work.BCD_Counter generic map(LIMIT => 23)
        port map ( clk => clk, reset => '0', en => en_alm_hr, tens => alm_hr_t, ones => alm_hr_u, carry => carry_alm_hr );

    -- 5. Alarm Logic
    trigger <= '1' when (time_hr_t = alm_hr_t and time_hr_u = alm_hr_u and time_min_t = alm_min_t and time_min_u = alm_min_u) else '0';

    alm_ctrl_inst : entity work.Alarm_Controller
        port map (
            clk => clk, tick_1Hz => tick_1Hz, tick_2Hz => tick_2Hz, trigger => trigger, btn_dismiss => db_dismiss, led_blink => led_alarm, alarm_active => alarm_active
        );

    buzzer_inst : entity work.Alarm_Buzzer_Tune
        port map (
            clk => clk, alarm_active => alarm_active, buzzer => buzzer
        );

    -- 6. Display Logic
    disp_fmt_inst : entity work.Display_Formatter
        port map (
            clk => clk, mode => mode, tick_2Hz => tick_2Hz,
            time_hr_t => time_hr_t, time_hr_u => time_hr_u, time_min_t => time_min_t, time_min_u => time_min_u,
            alm_hr_t => alm_hr_t, alm_hr_u => alm_hr_u, alm_min_t => alm_min_t, alm_min_u => alm_min_u,
            d3 => d3, d2 => d2, d1 => d1, d0 => d0, blank => blank
        );

    mux_inst : entity work.DisplayMux4
        port map (
            clk => clk, d3 => d3, d2 => d2, d1 => d1, d0 => d0, blank => blank, seg => seg, an => an
        );
    
    led_alarm_trigger <= trigger;
    led_alarm_status <= alarm_active;
    

end architecture rtl;
