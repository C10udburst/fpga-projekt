library ieee;
use ieee.std_logic_1164.all;

entity Alarm_Comparator is
    port (
        time_hr_t  : in natural range 0 to 9;
        time_hr_u  : in natural range 0 to 9;
        time_min_t : in natural range 0 to 9;
        time_min_u : in natural range 0 to 9;
        alm_hr_t   : in natural range 0 to 9;
        alm_hr_u   : in natural range 0 to 9;
        alm_min_t  : in natural range 0 to 9;
        alm_min_u  : in natural range 0 to 9;
        trigger    : out std_logic
    );
end entity Alarm_Comparator;

architecture rtl of Alarm_Comparator is
begin
    trigger <= '1' when (time_hr_t = alm_hr_t and time_hr_u = alm_hr_u and time_min_t = alm_min_t and time_min_u = alm_min_u) else '0';
end architecture rtl;
