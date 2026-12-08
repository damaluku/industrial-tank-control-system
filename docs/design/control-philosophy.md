# Control Philosophy

Document ID: CP-001
Revision: 00

## 1. Normal Operation

The system maintains the water level in TK101 at
an operator-adjustable setpoint, initially 60%.

LT101 measures the actual tank level and communicates
the measurement to the PLC.

LIC101 adjusts the position of LV101 to maintain
the desired tank level.

## 2. Automatic Mode

When the measured level is below the setpoint,
the controller increases the inlet valve opening.

When the measured level is above the setpoint,
the controller decreases the inlet valve opening.

## 3. Manual Mode

The operator may manually adjust the inlet valve
opening between 0% and 100%.

Protective interlocks remain active in manual mode.

## 4. High Level Protection

At 80% tank level, a high-level alarm is generated.

At 90%, the high-high level switch initiates
an inlet isolation trip.

XV101 closes and the LV101 command is forced to 0%.

## 5. Low Level Protection

At 30% tank level, a low-level alarm is generated.

At 20%, the low-low level switch initiates
an outlet pump trip to prevent dry running.

## 6. Pump Control

The pump may start only when:

- A valid start command is received.
- Tank level is above the low-low threshold.
- Motor overload protection is healthy.
- No pump trip is active.
- Required permissives are satisfied.

## 7. Fault Handling

A motor overload trip stops the pump.

An invalid level transmitter signal inhibits
automatic level control and closes the inlet valves.

Loss of instrument air causes the inlet valves
to move to their specified fail-closed positions.

## 8. Reset and Restart

Protective trips are latched.

Trips may only be reset after the initiating
condition has cleared.

Resetting a pump trip must not automatically
restart the pump.

Alarm acknowledgement must not bypass interlocks.

## 9. Safety Limitations

All protection functions described here are
educational simulation functions.

The PLC implementation is not an independently
certified safety instrumented system.
