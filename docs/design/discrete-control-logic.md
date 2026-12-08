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
