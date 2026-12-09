# Discrete Control Logic Specification

Document ID: DCL-001
Revision: 00

## Phase 4A - Alarm and Status Logic

### Rung 001 - High-High Level Alarm

Input: LSHH101
Output: LAHH101

Logic:
LAHH101 = LSHH101

### Rung 002 - Low-Low Level Alarm

Input: LSLL101
Output: LALL101

Logic:
LALL101 = LSLL101

### Rung 003 - Instrument Air Failure

Input: AIR_SUPPLY_OK
Output: AIR_FAULT

Logic:
AIR_FAULT = NOT AIR_SUPPLY_OK

### Rung 004 - Motor Overload Alarm

Input: P101_OL
Output: P101_OL_ALARM

Logic:
P101_OL_ALARM = P101_OL

## Design Considerations

- All variables are initially simulated.
- No physical I/O addresses are assigned.
- Each alarm output is written by one rung.
- Alarm indication is separate from protective trips.
- Alarm acknowledgement must not bypass protection.
- Protective interlocks will be implemented separately.

## Validation

Execute functional tests TC-401 through TC-408.

Record the actual results and any discrepancies.

## Safety Limitations

This implementation is intended for educational
simulation and is not a certified safety system.

## Phase 4B - Equipment Control and Protection

### Pump Protection

Pump trip causes:

- Low-low tank level
- Motor overload

The pump trip is latched and trip-dominant.

A reset clears the trip only when all initiating
pump trip conditions are absent.

### Pump Control

The pump requires:

- System enable
- Healthy low-low level condition
- Healthy motor overload status
- No latched pump trip
- Fresh start request

The pump command uses a seal-in circuit.

Stop requests and protective conditions take
priority over start requests.

### Inlet Protection

Inlet trip causes:

- High-high tank level
- Instrument air failure
- Invalid level transmitter measurement

The inlet trip is latched and trip-dominant.

### Inlet Valve Control

Opening the inlet isolation valve requires healthy
permissives and a fresh system enable request.

Resetting a trip does not automatically reopen
the inlet isolation valve.

### Restart Prevention

Rising-edge detection is implemented using
previous-state Boolean variables.

A held start or enable request must not cause
automatic restart after a protective trip.

### Implementation Status

- Rungs 001-004: Alarm and status logic
- Rungs 005-006: Protective trip causes
- Rungs 007-012: Rising-edge detection
- Rungs 013-014: Protective trip latches
- Rungs 015-016: Pump control
- Rungs 017-018: Inlet valve control

### Validation

Execute functional tests TC-409 through TC-428.

Record expected results, actual results and
pass/fail status for each test.

### Limitations

All logic is intended for educational simulation.

Physical motor and valve feedback verification,
analog output override, hardware fail-safe wiring,
alarm acknowledgement and independent safety
functions are not yet implemented.
