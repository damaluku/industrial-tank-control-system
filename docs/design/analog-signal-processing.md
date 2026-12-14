# Analog Signal Processing Specification

Document ID: ASP-001
Revision: 00

## 1. Purpose

Convert simulated raw analog input counts into
engineering measurements and validate the level
transmitter signal before executing control logic.

## 2. Measurement Range

Instrument: LT101
Raw range: 0-27648 counts
Current range: 4-20 mA
Level range: 0-100%
Height range: 0-2 m
Volume range: 0-10000 L

## 3. Scaling Equations

Normalized value = Raw / 27648.0

Level percentage = Normalized value \* 100.0

Transmitter current = 4.0 + Normalized value \* 16.0

Liquid height = Normalized value \* 2.0

Stored volume = Normalized value \* Tank capacity

## 4. Signal Validation

A measurement is considered valid when its
calculated current is between 3.8 and 20.5 mA,
inclusive.

Invalid measurements activate LT101_FAULT.

## 5. Protective Integration

Invalid level measurements initiate a latched
inlet protective trip through the existing
INLET_TRIP_CAUSE logic.

Restoring a healthy measurement does not
automatically reset the protective trip.

## 6. Execution Order

Analog calculations and validation execute
before discrete protection and equipment
control logic.

## 7. Validation

Execute functional tests TC-501 through TC-516.

## 8. Design Limitations

The raw input range is a simulation convention.

Out-of-range values remain unclamped for
diagnostic purposes.

Negative or above-capacity calculated values
do not represent actual physical tank conditions.

Physical analog input module diagnostics,
hardware calibration and independent safety
validation are outside the current scope.
