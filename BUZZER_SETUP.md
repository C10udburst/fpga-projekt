# Basys3 Buzzer Setup Guide

This project now exposes a top-level output named buzzer from the clock design. The signal plays a repeating tune while the alarm is active (until dismissed or timeout).

## 1. Hardware Connection

Recommended: use a small active or passive buzzer module through a transistor driver (safe for Basys3 I/O current limits).

Minimal NPN driver example (2N2222):
- Basys3 JA4 (signal) -> 1k resistor -> transistor base
- Transistor emitter -> GND
- Transistor collector -> buzzer negative terminal
- Buzzer positive terminal -> 3.3V (or module VCC)
- Basys3 GND must be shared with buzzer circuit GND

If your buzzer is inductive, add a flyback diode across buzzer terminals:
- Diode cathode to +V
- Diode anode to transistor collector

## 2. Port Already Added in VHDL

The top-level entity now has:
- buzzer : out std_logic

No extra RTL changes are needed unless you want a different melody.

## 3. Enable in Constraints (.xdc)

Add these lines to your active project .xdc file (or uncomment equivalent lines in your Basys3 master XDC):

```tcl
## Buzzer output on Pmod JA4
set_property PACKAGE_PIN G2 [get_ports {buzzer}]
set_property IOSTANDARD LVCMOS33 [get_ports {buzzer}]
```

On Basys3, PACKAGE_PIN G2 corresponds to JA4.

## 4. Vivado Steps

1. Open your Vivado project.
2. Ensure all updated VHDL files are in Sources, including Alarm_Buzzer_Tune.vhd.
3. Add or update your .xdc with the buzzer pin lines above.
4. Run Synthesis -> Implementation -> Generate Bitstream.
5. Program the Basys3 and test by setting alarm time close to current time.

## 5. Quick Troubleshooting

- No sound:
  - Verify wiring and common ground.
  - Verify buzzer line in constraints uses get_ports {buzzer}.
  - Check that your top module in Vivado is Digital_Clock_Top.
- Constant tone or wrong behavior:
  - Confirm alarm is actually active (led_alarm should blink).
- DRC pin errors:
  - Check that no other port uses PACKAGE_PIN G2.
