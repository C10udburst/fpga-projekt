library ieee;
use ieee.std_logic_1164.all;

entity Alarm_Comparator_tb is
end entity Alarm_Comparator_tb;

architecture sim of Alarm_Comparator_tb is
    signal time_hr_t, time_hr_u, time_min_t, time_min_u : natural range 0 to 9 := 0;
    signal alm_hr_t, alm_hr_u, alm_min_t, alm_min_u     : natural range 0 to 9 := 0;
    signal trigger : std_logic;
begin
    uut: entity work.Alarm_Comparator
        port map (
            time_hr_t => time_hr_t, time_hr_u => time_hr_u, time_min_t => time_min_t, time_min_u => time_min_u,
            alm_hr_t => alm_hr_t, alm_hr_u => alm_hr_u, alm_min_t => alm_min_t, alm_min_u => alm_min_u,
            trigger => trigger
        );

    stim_proc: process
    begin
        wait for 10 ns;
        time_hr_t <= 1; time_hr_u <= 2; time_min_t <= 3; time_min_u <= 4;
        alm_hr_t <= 1; alm_hr_u <= 2; alm_min_t <= 3; alm_min_u <= 4;
        wait for 10 ns;
        time_min_u <= 5;
        wait;
    end process;
end architecture sim;
