# Analog Signal Processing and Valve Control — Test Plan and Results

## 1. Document Information

| Parameter            | Description                                |
| -------------------- | ------------------------------------------ |
| Project              | TankControlSystem                          |
| Project Title        | Instrumentation and Process Control System |
| Author               | Damian Aluku                               |
| Platform             | OpenPLC Editor                             |
| Programming Language | Ladder Diagram (LD)                        |
| Development Branch   | feat/analog-signal-processing              |
| Document Version     | 2.0                                        |
| Test Environment     | OpenPLC Simulation                         |
| Document Status      | Pending Test Completion                    |

---

## 2. Purpose

The purpose of this document is to verify and validate the analog
signal processing, transmitter diagnostics, level alarm hysteresis,
valve control, protective overrides and analog output scaling
implemented in the TankControlSystem project.

The following development phases are covered:

- Phase 5A — Analog Signal Processing
- Phase 5B — Analog Level Alarms and Hysteresis
- Phase 5C — Analog Valve Control and Protective Overrides

Testing is performed in an isolated simulated PLC environment.

---

## 3. Test Scope

| Phase | Description                        | Test Cases       | Total |
| ----- | ---------------------------------- | ---------------- | ----: |
| 5A    | Analog signal processing           | TC-501 to TC-516 |    16 |
| 5B    | Analog alarms and hysteresis       | TC-517 to TC-531 |    15 |
| 5C    | Analog valve control and overrides | TC-532 to TC-553 |    22 |
|       | Total                              |                  |    53 |

### Functions Under Test

- Raw analog input conversion
- Analog signal normalization
- Engineering unit scaling
- 4–20 mA signal conversion
- Transmitter validity monitoring
- Transmitter fault detection
- Underrange and overrange detection
- High and low level alarm activation
- Alarm clearing and hysteresis
- Process variable limiting
- Measurement control quality
- Manual and automatic mode selection
- Valve command limiting
- Valve operating permissives
- Protective valve overrides
- Analog output scaling
- Trip recovery and restart behavior

### Functions Outside the Current Scope

- PID controller calculation and tuning
- Integral anti-windup
- Bumpless transfer
- HMI/SCADA integration
- Physical instrumentation calibration
- Hardware commissioning

---

## 4. System Configuration

### 4.1 Tank Parameters

| Parameter                  |               Value |
| -------------------------- | ------------------: |
| Tank Tag                   |               T-101 |
| Tank Capacity              |             10000 L |
| Maximum Tank Height        |               2.0 m |
| Minimum Tank Level         |                  0% |
| Maximum Tank Level         |                100% |
| Normal Control Setpoint    |                 60% |
| High Level Alarm Setpoint  |                 80% |
| Low Level Alarm Setpoint   |                 30% |
| High Alarm Deadband        | 5 percentage points |
| Low Alarm Deadband         | 5 percentage points |
| High Alarm Reset Threshold |                 75% |
| Low Alarm Reset Threshold  |                 35% |

### 4.2 Level Transmitter Configuration

| Parameter                  | Value             |
| -------------------------- | ----------------- |
| Instrument Tag             | LT-101            |
| Signal Type                | Analog Input      |
| Nominal Signal Range       | 4–20 mA           |
| Nominal Raw Input Range    | 0–27648           |
| Engineering Range          | 0–100%            |
| Lower Validation Threshold | 3.8 mA            |
| Upper Validation Threshold | 20.5 mA           |
| Underrange Condition       | Current < 4.0 mA  |
| Overrange Condition        | Current > 20.0 mA |

### 4.3 Control Valve Configuration

| Parameter                   | Value               |
| --------------------------- | ------------------- |
| Instrument Tag              | LV-101              |
| Valve Function              | Inlet Level Control |
| Fail Position               | Fail Closed         |
| Signal Type                 | Analog Output       |
| Nominal Output Signal       | 4–20 mA             |
| Simulated Raw Output Range  | 0–27648             |
| Valve Command Range         | 0–100%              |
| Protective Override Command | 0%                  |

The raw analog ranges and current thresholds are specific to this
simulation. Physical transmitter, actuator and analog module
specifications must be verified before any hardware implementation.

---

## 5. Test Preconditions

Before performing the tests:

- [ ] PLC program has been saved.
- [ ] PLC program compiles without errors.
- [ ] OpenPLC simulation is running.
- [ ] Debugger is connected.
- [ ] Required variables are available for monitoring.
- [ ] No physical process equipment is connected.
- [ ] Existing simulation forces have been removed.
- [ ] Alarm setpoints are correctly configured.
- [ ] Tank capacity is set to 10000 L.
- [ ] Normal operating permissives are established where required.

### Test Status Definitions

| Status  | Description                                             |
| ------- | ------------------------------------------------------- |
| Pass    | Actual result matches the expected result               |
| Fail    | Actual result differs from the expected result          |
| Not Run | Test has not yet been executed                          |
| Blocked | Test cannot be executed due to an identified limitation |

### Acceptance Criteria

- Boolean outputs must match expected values exactly.
- Engineering values must agree with the specified scaling formulas.
- Minor floating-point differences are acceptable.
- Integer output conversion must be consistent with the PLC runtime.
- Alarm hysteresis must operate in the specified test sequence.
- Protective overrides must take priority over normal valve commands.
- Test results must be supported by actual debugger observations.

---

# PHASE 5A — ANALOG SIGNAL PROCESSING

## 6. Phase 5A Objective

Verify the conversion of the LT-101 raw analog input into current,
percentage level, liquid height and liquid volume.

Verify transmitter validation and its integration with the existing
inlet trip logic.

## 6.1 Ladder Logic Reference

| Rung | Function                        | Block           | Output           |
| ---- | ------------------------------- | --------------- | ---------------- |
| A01  | Raw input type conversion       | INT_TO_REAL     | LT101_RAW_REAL   |
| A02  | Signal normalization            | DIV             | LT101_NORM       |
| A03  | Percentage level scaling        | MUL             | LT101_PV         |
| A04  | Current span calculation        | MUL             | LT101_MA_SPAN    |
| A05  | Transmitter current calculation | ADD             | LT101_MA         |
| A06  | Liquid height calculation       | MUL             | LT101_HEIGHT     |
| A07  | Liquid volume calculation       | MUL             | LT101_VOLUME     |
| A08  | Lower signal validation         | GE              | LT101_LOW_OK     |
| A09  | Upper signal validation         | LE              | LT101_HIGH_OK    |
| A10  | Transmitter validity            | Series contacts | LT101_VALID      |
| A11  | Transmitter fault               | NC contact      | LT101_FAULT      |
| A12  | Transmitter underrange          | LT              | LT101_UNDERRANGE |
| A13  | Transmitter overrange           | GT              | LT101_OVERRANGE  |

## 6.2 Scaling Equations

```iecst
LT101_RAW_REAL := INT_TO_REAL(LT101_RAW);

LT101_NORM := LT101_RAW_REAL / 27648.0;

LT101_PV := LT101_NORM * 100.0;

LT101_MA_SPAN := LT101_NORM * 16.0;

LT101_MA := LT101_MA_SPAN + 4.0;

LT101_HEIGHT := LT101_NORM * 2.0;

LT101_VOLUME := LT101_NORM * TANK_CAPACITY;
```

## 6.3 Transmitter Validation Logic

```iecst
LT101_LOW_OK := LT101_MA >= 3.8;

LT101_HIGH_OK := LT101_MA <= 20.5;

LT101_VALID := LT101_LOW_OK AND LT101_HIGH_OK;

LT101_FAULT := NOT LT101_VALID;

LT101_UNDERRANGE := LT101_MA < 4.0;

LT101_OVERRANGE := LT101_MA > 20.0;
```

## 6.4 Analog Scaling Tests

| Test ID | Description               | Raw Input | Expected Current | Expected Level | Expected Height | Expected Volume | Status  |
| ------- | ------------------------- | --------: | ---------------: | -------------: | --------------: | --------------: | ------- |
| TC-501  | Zero-scale input          |         0 |           4.0 mA |             0% |           0.0 m |             0 L | Not Run |
| TC-502  | Quarter-scale input       |      6912 |           8.0 mA |            25% |           0.5 m |          2500 L | Not Run |
| TC-503  | Mid-scale input           |     13824 |          12.0 mA |            50% |           1.0 m |          5000 L | Not Run |
| TC-504  | Three-quarter-scale input |     20736 |          16.0 mA |            75% |           1.5 m |          7500 L | Not Run |
| TC-505  | Full-scale input          |     27648 |          20.0 mA |           100% |           2.0 m |         10000 L | Not Run |

### Test Procedure

1. Open the OpenPLC debugger.
2. Locate LT101_RAW.
3. Apply each raw input value.
4. Monitor the calculated analog variables.
5. Compare actual and expected values.
6. Record the test results.

---

## 6.5 Transmitter Diagnostic Tests

| Test ID | Description                    | Raw Input | Approx. Current | VALID | FAULT | UNDERRANGE | OVERRANGE | Status  |
| ------- | ------------------------------ | --------: | --------------: | ----- | ----- | ---------- | --------- | ------- |
| TC-506  | Just below nominal lower range |        -1 |      3.99942 mA | TRUE  | FALSE | TRUE       | FALSE     | Not Run |
| TC-507  | Just inside lower valid limit  |      -345 |      3.80035 mA | TRUE  | FALSE | TRUE       | FALSE     | Not Run |
| TC-508  | Just outside lower valid limit |      -346 |      3.79977 mA | FALSE | TRUE  | TRUE       | FALSE     | Not Run |
| TC-509  | Just above nominal upper range |     27649 |     20.00058 mA | TRUE  | FALSE | FALSE      | TRUE      | Not Run |
| TC-510  | Upper validation boundary      |     28512 |     20.50000 mA | TRUE  | FALSE | FALSE      | TRUE      | Not Run |
| TC-511  | Just outside upper valid limit |     28513 |     20.50058 mA | FALSE | TRUE  | FALSE      | TRUE      | Not Run |
| TC-512  | Zero-current simulation        |     -6912 |          0.0 mA | FALSE | TRUE  | TRUE       | FALSE     | Not Run |
| TC-513  | Maximum signed INT simulation  |     32767 |     22.96238 mA | FALSE | TRUE  | FALSE      | TRUE      | Not Run |

### Diagnostic Interpretation

- The transmitter signal is nominally within range from 4 to 20 mA.
- The transmitter is considered valid from 3.8 to 20.5 mA.
- A signal outside the nominal range can still be considered valid.
- Underrange and overrange are detected independently of validity.
- A transmitter fault occurs outside the configured validation limits.
- Exactly 3.8 mA cannot be represented by an integer raw count under
  the adopted scaling convention.

Negative raw inputs and values above 27648 are intentionally used
to simulate abnormal transmitter readings.

---

## 6.6 Inlet Trip Integration Tests

### Existing Trip Logic

```iecst
INLET_TRIP_CAUSE := LSHH101
                    OR AIR_FAULT
                    OR NOT LT101_VALID;

INLET_TRIP := INLET_TRIP_CAUSE
              OR (INLET_TRIP AND NOT TRIP_RESET_PULSE);
```

Before testing, establish normal operating conditions:

- LSHH101 = FALSE
- AIR_FAULT = FALSE
- LT101_RAW = 13824
- INLET_TRIP = FALSE
- XV101_CMD = TRUE

Use the normal reset and system enable procedure to establish
these conditions.

| Test ID | Description                        | Test Action                                                                          | Expected Result                                                                    | Status  |
| ------- | ---------------------------------- | ------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------- | ------- |
| TC-514  | Invalid transmitter initiates trip | Set LT101_RAW to -346 and attempt trip reset while the fault remains active          | LT101_FAULT = TRUE; INLET_TRIP = TRUE; XV101_CMD = FALSE                           | Not Run |
| TC-515  | Transmitter recovery               | Restore LT101_RAW to 13824 without resetting the trip                                | LT101_VALID = TRUE; LT101_FAULT = FALSE; INLET_TRIP remains TRUE                   | Not Run |
| TC-516  | Trip reset and restart             | Clear all trip causes, issue a new reset pulse, then issue a new system enable pulse | Trip clears; XV101_CMD remains FALSE until normal restart conditions are satisfied | Not Run |

## 6.7 Phase 5A Acceptance Checklist

- [ ] Raw input conversion verified.
- [ ] Signal normalization verified.
- [ ] Percentage scaling verified.
- [ ] Current calculation verified.
- [ ] Liquid height calculation verified.
- [ ] Liquid volume calculation verified.
- [ ] Transmitter validation verified.
- [ ] Underrange and overrange detection verified.
- [ ] Transmitter fault detection verified.
- [ ] Inlet trip integration verified.
- [ ] All test results recorded.

**Phase 5A Status: Pending test acceptance**

---

# PHASE 5B — ANALOG LEVEL ALARMS AND HYSTERESIS

## 7. Phase 5B Objective

Verify high and low level alarm operation, alarm hysteresis,
process variable limiting and transmitter suitability for
automatic control.

## 7.1 Ladder Logic Reference

| Rung | Function                    | Block           | Output           |
| ---- | --------------------------- | --------------- | ---------------- |
| B01  | High alarm reset threshold  | SUB             | LEVEL_H_RESET    |
| B02  | Low alarm reset threshold   | ADD             | LEVEL_L_RESET    |
| B03  | High alarm activation       | GE              | LAH101_SET       |
| B04  | High alarm clearing         | LE              | LAH101_CLEAR     |
| B05  | Low alarm activation        | LE              | LAL101_SET       |
| B06  | Low alarm clearing          | GE              | LAL101_CLEAR     |
| B07  | High alarm hysteresis       | Seal-in circuit | LAH101           |
| B08  | Low alarm hysteresis        | Seal-in circuit | LAL101           |
| B09  | Process variable limiting   | LIMIT           | LT101_PV_LIMITED |
| B10  | Measurement control quality | Series contacts | LT101_CONTROL_OK |

## 7.2 Alarm Configuration

| Alarm   | Activation Threshold | Reset Threshold |            Deadband |
| ------- | -------------------: | --------------: | ------------------: |
| LAH-101 |                  80% |             75% | 5 percentage points |
| LAL-101 |                  30% |             35% | 5 percentage points |

## 7.3 Alarm Logic

```iecst
LEVEL_H_RESET := LEVEL_H_SP - LEVEL_H_DB;

LEVEL_L_RESET := LEVEL_L_SP + LEVEL_L_DB;

LAH101_SET := LT101_PV >= LEVEL_H_SP;

LAH101_CLEAR := LT101_PV <= LEVEL_H_RESET;

LAL101_SET := LT101_PV <= LEVEL_L_SP;

LAL101_CLEAR := LT101_PV >= LEVEL_L_RESET;

LAH101 := LT101_VALID
          AND (LAH101_SET
          OR (LAH101 AND NOT LAH101_CLEAR));

LAL101 := LT101_VALID
          AND (LAL101_SET
          OR (LAL101 AND NOT LAL101_CLEAR));
```

## 7.4 Process Variable Limiting

```iecst
LT101_PV_LIMITED := LIMIT(
    0.0,
    LT101_PV,
    100.0
);
```

## 7.5 Measurement Control Quality

```iecst
LT101_CONTROL_OK := LT101_VALID
                    AND NOT LT101_UNDERRANGE
                    AND NOT LT101_OVERRANGE;
```

---

## 7.6 High Level Alarm Hysteresis Tests

Execute the following tests in the specified order without
restarting the simulation between test cases.

| Test ID | Description                      | Raw Input | Approx. Tank Level | Expected LAH101 | Status  |
| ------- | -------------------------------- | --------: | -----------------: | --------------- | ------- |
| TC-517  | Initial normal level             |     13824 |                50% | FALSE           | Not Run |
| TC-518  | Level below high alarm           |     21842 |                79% | FALSE           | Not Run |
| TC-519  | High alarm activation            |     22119 |                80% | TRUE            | Not Run |
| TC-520  | Level above high alarm           |     23501 |                85% | TRUE            | Not Run |
| TC-521  | Level decreases into deadband    |     21565 |                78% | TRUE            | Not Run |
| TC-522  | Level approaches reset threshold |     21012 |                76% | TRUE            | Not Run |
| TC-523  | High alarm clears                |     20736 |                75% | FALSE           | Not Run |

### Expected Behavior

The high level alarm activates when the measured tank level
reaches or exceeds 80%.

After activation, the alarm remains active while the level
decreases through the deadband.

The alarm clears when the measured level reaches 75% or below.

---

## 7.7 Low Level Alarm Hysteresis Tests

Execute the following tests in the specified order.

| Test ID | Description                      | Raw Input | Approx. Tank Level | Expected LAL101 | Status  |
| ------- | -------------------------------- | --------: | -----------------: | --------------- | ------- |
| TC-524  | Initial normal level             |     13824 |                50% | FALSE           | Not Run |
| TC-525  | Level above low alarm            |      8571 |                31% | FALSE           | Not Run |
| TC-526  | Low alarm activation             |      8294 |                30% | TRUE            | Not Run |
| TC-527  | Level below low alarm            |      6912 |                25% | TRUE            | Not Run |
| TC-528  | Level increases into deadband    |      8847 |                32% | TRUE            | Not Run |
| TC-529  | Level approaches reset threshold |      9400 |                34% | TRUE            | Not Run |
| TC-530  | Low alarm clears                 |      9677 |                35% | FALSE           | Not Run |

### Expected Behavior

The low level alarm activates when the measured tank level
reaches 30% or below.

After activation, the alarm remains active while the level
increases through the deadband.

The alarm clears when the measured tank level reaches or
exceeds 35%.

The raw inputs are selected to cross the appropriate alarm
thresholds while accounting for integer rounding.

---

## 7.8 Process Variable Limiting and Control Quality Tests

**Test ID: TC-531**

| Subtest | Raw Input | Approx. Current | Limited PV | VALID | CONTROL_OK | Status  |
| ------- | --------: | --------------: | ---------: | ----- | ---------- | ------- |
| TC-531a |     13824 |         12.0 mA |        50% | TRUE  | TRUE       | Not Run |
| TC-531b |      -173 |          3.9 mA |         0% | TRUE  | FALSE      | Not Run |
| TC-531c |     27994 |         20.2 mA |       100% | TRUE  | FALSE      | Not Run |
| TC-531d |      -346 |      3.79977 mA |         0% | FALSE | FALSE      | Not Run |
| TC-531e |     28513 |     20.50058 mA |       100% | FALSE | FALSE      | Not Run |

TC-531 is considered passed only when all five subtests pass.

### Additional Fault Verification

When LT101_VALID becomes FALSE, verify that:

- [ ] LT101_FAULT becomes TRUE.
- [ ] LAH101 becomes FALSE.
- [ ] LAL101 becomes FALSE.
- [ ] LT101_CONTROL_OK becomes FALSE.
- [ ] The existing inlet trip logic activates.
- [ ] The limited process variable remains within 0–100%.

Repeat the invalid-signal test after activating LAH101 and
again after activating LAL101 to confirm that both alarms
respond correctly to an invalid transmitter signal.

The analog level alarms are suppressed during an invalid
measurement. The transmitter fault and independent discrete
level protection remain responsible for fault indication
and applicable protective action.

Process variable limiting does not make an invalid
measurement suitable for automatic control.

## 7.9 Phase 5B Acceptance Checklist

- [ ] High alarm reset threshold equals 75%.
- [ ] Low alarm reset threshold equals 35%.
- [ ] High alarm activates correctly.
- [ ] High alarm hysteresis operates correctly.
- [ ] High alarm clears correctly.
- [ ] Low alarm activates correctly.
- [ ] Low alarm hysteresis operates correctly.
- [ ] Low alarm clears correctly.
- [ ] Invalid transmitter signals suppress analog alarms.
- [ ] Process variable is limited to 0–100%.
- [ ] Measurement control quality operates correctly.
- [ ] All test results recorded.

**Phase 5B Status: Pending test acceptance**

---

# PHASE 5C — ANALOG VALVE CONTROL AND PROTECTIVE OVERRIDES

## 8. Phase 5C Objective

Verify manual and automatic valve control, valve command limiting,
operating permissives, protective overrides and analog output
scaling for LV-101.

## 8.1 Ladder Logic Reference

| Rung | Function                        | Block           | Output           |
| ---- | ------------------------------- | --------------- | ---------------- |
| C01  | Manual/automatic mode selection | SEL             | LV101_SELECTED   |
| C02  | Valve command limiting          | LIMIT           | LV101_LIMITED    |
| C03  | Valve operating permissive      | Series contacts | LV101_PERMISSIVE |
| C04  | Protective override             | SEL             | LV101_OUTPUT     |
| C05  | Output normalization            | DIV             | LV101_NORM       |
| C06  | Analog output scaling           | MUL             | LV101_RAW_REAL   |
| C07  | Analog output type conversion   | REAL_TO_INT     | LV101_RAW_OUT    |

## 8.2 Valve Control Logic

```iecst
LV101_SELECTED := SEL(
    AUTO_MODE,
    LV101_MANUAL,
    PID_OUTPUT
);

LV101_LIMITED := LIMIT(
    0.0,
    LV101_SELECTED,
    100.0
);

LV101_PERMISSIVE := SYSTEM_ENABLE
                    AND AIR_SUPPLY_OK
                    AND LT101_CONTROL_OK
                    AND NOT LSHH101
                    AND NOT INLET_TRIP
                    AND XV101_CMD;

LV101_OUTPUT := SEL(
    LV101_PERMISSIVE,
    0.0,
    LV101_LIMITED
);

LV101_NORM := LV101_OUTPUT / 100.0;

LV101_RAW_REAL := LV101_NORM * 27648.0;

LV101_RAW_OUT := REAL_TO_INT(LV101_RAW_REAL);
```

The XV101_CMD condition represents the commanded state of
the inlet isolation valve, not physical position feedback.

## 8.3 Valve Operating Modes

| Condition                | Expected Valve Behavior     |
| ------------------------ | --------------------------- |
| AUTO_MODE = FALSE        | Follow manual command       |
| AUTO_MODE = TRUE         | Follow simulated PID output |
| LV101_PERMISSIVE = TRUE  | Follow limited valve demand |
| LV101_PERMISSIVE = FALSE | Command valve to 0%         |

Protective overrides take priority over manual and automatic
operating modes.

## 8.4 Normal Operating Test Conditions

| Variable         | Required Value |
| ---------------- | -------------- |
| SYSTEM_ENABLE    | TRUE           |
| AIR_SUPPLY_OK    | TRUE           |
| LT101_RAW        | 13824          |
| LT101_VALID      | TRUE           |
| LT101_CONTROL_OK | TRUE           |
| LSHH101          | FALSE          |
| LSLL101          | FALSE          |
| INLET_TRIP       | FALSE          |
| XV101_CMD        | TRUE           |
| LV101_PERMISSIVE | TRUE           |

Use the normal reset and enable sequence to establish the
required conditions. Do not bypass the operating permissives.

---

## 8.5 Manual Valve Control Tests

Set AUTO_MODE to FALSE.

| Test ID | Description        | Manual Demand | Expected Valve Output | Expected Raw Output | Equivalent Current | Status  |
| ------- | ------------------ | ------------: | --------------------: | ------------------: | -----------------: | ------- |
| TC-532  | Fully closed       |            0% |                    0% |                   0 |               4 mA | Not Run |
| TC-533  | Quarter open       |           25% |                   25% |                6912 |               8 mA | Not Run |
| TC-534  | Half open          |           50% |                   50% |               13824 |              12 mA | Not Run |
| TC-535  | Three-quarter open |           75% |                   75% |               20736 |              16 mA | Not Run |
| TC-536  | Fully open         |          100% |                  100% |               27648 |              20 mA | Not Run |

### Test Procedure

1. Establish normal operating conditions.
2. Set AUTO_MODE to FALSE.
3. Apply each manual valve demand.
4. Monitor LV101_SELECTED.
5. Monitor LV101_LIMITED.
6. Monitor LV101_OUTPUT.
7. Monitor LV101_NORM.
8. Monitor LV101_RAW_REAL.
9. Monitor LV101_RAW_OUT.
10. Compare actual results with expected values.

The equivalent current is calculated from the simulated
0–100% valve command and the assumed 4–20 mA output mapping.

---

## 8.6 Valve Command Limiting Tests

Maintain normal operating permissives and manual mode.

| Test ID | Description            | Manual Demand | Expected Selected | Expected Limited | Expected Output | Raw Output | Status  |
| ------- | ---------------------- | ------------: | ----------------: | ---------------: | --------------: | ---------: | ------- |
| TC-537  | Negative valve demand  |          -20% |              -20% |               0% |              0% |          0 | Not Run |
| TC-538  | Excessive valve demand |          120% |              120% |             100% |            100% |      27648 | Not Run |
| TC-539  | Normal valve demand    |           60% |               60% |              60% |             60% |      16589 | Not Run |

### Expected Behavior

- Negative valve demands are limited to 0%.
- Valve demands above 100% are limited to 100%.
- Commands within the valid operating range are unchanged.

---

## 8.7 Manual and Automatic Mode Selection Tests

Configure the following simulated demands:

```iecst
LV101_MANUAL := 40.0;

PID_OUTPUT := 75.0;
```

| Test ID | Description           | AUTO_MODE | Expected Selected Output | Expected Valve Output | Raw Output | Status  |
| ------- | --------------------- | --------- | -----------------------: | --------------------: | ---------: | ------- |
| TC-540  | Select manual mode    | FALSE     |                      40% |                   40% |      11059 | Not Run |
| TC-541  | Select automatic mode | TRUE      |                      75% |                   75% |      20736 | Not Run |
| TC-542  | Return to manual mode | FALSE     |                      40% |                   40% |      11059 | Not Run |

PID_OUTPUT is a simulated controller demand during Phase 5C.

The actual PID algorithm and bumpless mode transfer will be
implemented and tested in Phase 6.

---

## 8.8 Protective Override Tests

Set AUTO_MODE to FALSE and LV101_MANUAL to 75%.

Introduce one abnormal operating condition at a time.

Restore normal operating conditions and perform any required
trip reset and restart before beginning the next test.

| Test ID | Description             | Test Condition        | Expected Permissive | Expected Output | Raw Output | Status  |
| ------- | ----------------------- | --------------------- | ------------------- | --------------: | ---------: | ------- |
| TC-543  | System disabled         | SYSTEM_ENABLE = FALSE | FALSE               |              0% |          0 | Not Run |
| TC-544  | Instrument air failure  | AIR_SUPPLY_OK = FALSE | FALSE               |              0% |          0 | Not Run |
| TC-545  | High-high level         | LSHH101 = TRUE        | FALSE               |              0% |          0 | Not Run |
| TC-546  | Lower transmitter fault | LT101_RAW = -346      | FALSE               |              0% |          0 | Not Run |
| TC-547  | Upper transmitter fault | LT101_RAW = 28513     | FALSE               |              0% |          0 | Not Run |
| TC-548  | Transmitter underrange  | LT101_RAW = -173      | FALSE               |              0% |          0 | Not Run |
| TC-549  | Transmitter overrange   | LT101_RAW = 27994     | FALSE               |              0% |          0 | Not Run |

### Variables to Monitor

- LV101_PERMISSIVE
- LV101_SELECTED
- LV101_LIMITED
- LV101_OUTPUT
- LV101_RAW_OUT
- LT101_CONTROL_OK
- INLET_TRIP
- XV101_CMD

### Expected Behavior

Whenever a required operating permissive becomes FALSE,
LV101_OUTPUT must become 0%.

LV101_RAW_OUT must also become 0.

The protective override must operate regardless of the
selected valve demand.

Repeat at least one protective override test in automatic
mode with a nonzero simulated PID_OUTPUT. The result must
also be a 0% final valve command.

---

## 8.9 Trip Recovery and Restart Tests

Establish normal operating conditions with:

- AUTO_MODE = FALSE
- LV101_MANUAL = 75%
- LV101_OUTPUT = 75%
- LV101_RAW_OUT = 20736

Perform the following tests sequentially.

| Test ID | Description          | Test Action                                                          | Expected Trip | Expected XV101_CMD | Expected Valve Output | Status  |
| ------- | -------------------- | -------------------------------------------------------------------- | ------------- | ------------------ | --------------------- | ------- |
| TC-550  | High-high level trip | Activate LSHH101                                                     | TRUE          | FALSE              | 0%                    | Not Run |
| TC-551  | Trip cause cleared   | Clear LSHH101 without resetting the trip                             | TRUE          | FALSE              | 0%                    | Not Run |
| TC-552  | Trip reset           | Issue a valid reset pulse after clearing the trip cause              | FALSE         | FALSE              | 0%                    | Not Run |
| TC-553  | Controlled restart   | Issue a new system enable rising edge with all permissives satisfied | FALSE         | TRUE               | 75%                   | Not Run |

### Expected Restart Behavior

A latched inlet trip must prevent automatic reopening of
the inlet valves after the original trip cause disappears.

A valid trip reset must be performed, followed by the normal
system restart procedure.

A non-latching measurement control-quality override may
recover when the measurement returns to its nominal range,
provided all other operating permissives remain satisfied.

---

## 8.10 Phase 5C Acceptance Checklist

- [ ] Manual mode selection verified.
- [ ] Automatic mode selection verified.
- [ ] Lower valve output limit verified.
- [ ] Upper valve output limit verified.
- [ ] Normal valve demand verified.
- [ ] Valve operating permissives verified.
- [ ] Protective overrides verified.
- [ ] Automatic-mode protective override verified.
- [ ] Analog output normalization verified.
- [ ] Raw output scaling verified.
- [ ] REAL_TO_INT conversion verified.
- [ ] Trip latching verified.
- [ ] Trip reset verified.
- [ ] Controlled restart verified.
- [ ] All test results recorded.

**Phase 5C Status: Pending test acceptance**

---

# 9. CONSOLIDATED TEST EXECUTION RECORD

## 9.1 Test Execution Information

| Parameter               | Details      |
| ----------------------- | ------------ |
| Tester                  | Damian Aluku |
| Test Date               |              |
| OpenPLC Editor Version  |              |
| OpenPLC Runtime Version |              |
| Git Commit Reference    |              |
| Test Environment        | Simulation   |
| Reviewer                |              |

## 9.2 Actual Test Results

| Test ID | Phase | Actual Result | Status  | Evidence Reference |
| ------- | ----- | ------------- | ------- | ------------------ |
| TC-501  | 5A    |               | Not Run |                    |
| TC-502  | 5A    |               | Not Run |                    |
| TC-503  | 5A    |               | Not Run |                    |
| TC-504  | 5A    |               | Not Run |                    |
| TC-505  | 5A    |               | Not Run |                    |
| TC-506  | 5A    |               | Not Run |                    |
| TC-507  | 5A    |               | Not Run |                    |
| TC-508  | 5A    |               | Not Run |                    |
| TC-509  | 5A    |               | Not Run |                    |
| TC-510  | 5A    |               | Not Run |                    |
| TC-511  | 5A    |               | Not Run |                    |
| TC-512  | 5A    |               | Not Run |                    |
| TC-513  | 5A    |               | Not Run |                    |
| TC-514  | 5A    |               | Not Run |                    |
| TC-515  | 5A    |               | Not Run |                    |
| TC-516  | 5A    |               | Not Run |                    |
| TC-517  | 5B    |               | Not Run |                    |
| TC-518  | 5B    |               | Not Run |                    |
| TC-519  | 5B    |               | Not Run |                    |
| TC-520  | 5B    |               | Not Run |                    |
| TC-521  | 5B    |               | Not Run |                    |
| TC-522  | 5B    |               | Not Run |                    |
| TC-523  | 5B    |               | Not Run |                    |
| TC-524  | 5B    |               | Not Run |                    |
| TC-525  | 5B    |               | Not Run |                    |
| TC-526  | 5B    |               | Not Run |                    |
| TC-527  | 5B    |               | Not Run |                    |
| TC-528  | 5B    |               | Not Run |                    |
| TC-529  | 5B    |               | Not Run |                    |
| TC-530  | 5B    |               | Not Run |                    |
| TC-531  | 5B    |               | Not Run |                    |
| TC-532  | 5C    |               | Not Run |                    |
| TC-533  | 5C    |               | Not Run |                    |
| TC-534  | 5C    |               | Not Run |                    |
| TC-535  | 5C    |               | Not Run |                    |
| TC-536  | 5C    |               | Not Run |                    |
| TC-537  | 5C    |               | Not Run |                    |
| TC-538  | 5C    |               | Not Run |                    |
| TC-539  | 5C    |               | Not Run |                    |
| TC-540  | 5C    |               | Not Run |                    |
| TC-541  | 5C    |               | Not Run |                    |
| TC-542  | 5C    |               | Not Run |                    |
| TC-543  | 5C    |               | Not Run |                    |
| TC-544  | 5C    |               | Not Run |                    |
| TC-545  | 5C    |               | Not Run |                    |
| TC-546  | 5C    |               | Not Run |                    |
| TC-547  | 5C    |               | Not Run |                    |
| TC-548  | 5C    |               | Not Run |                    |
| TC-549  | 5C    |               | Not Run |                    |
| TC-550  | 5C    |               | Not Run |                    |
| TC-551  | 5C    |               | Not Run |                    |
| TC-552  | 5C    |               | Not Run |                    |
| TC-553  | 5C    |               | Not Run |                    |

---

# 10. TEST SUMMARY

## 10.1 Results by Phase

| Phase     | Total Tests | Passed | Failed | Blocked | Not Run |
| --------- | ----------: | -----: | -----: | ------: | ------: |
| Phase 5A  |          16 |      0 |      0 |       0 |      16 |
| Phase 5B  |          15 |      0 |      0 |       0 |      15 |
| Phase 5C  |          22 |      0 |      0 |       0 |      22 |
| **Total** |      **53** |  **0** |  **0** |   **0** |  **53** |

## 10.2 Overall Test Results

| Metric                    | Result  |
| ------------------------- | ------- |
| Total Planned Tests       | 53      |
| Total Executed Tests      | 0       |
| Total Passed Tests        | 0       |
| Total Failed Tests        | 0       |
| Total Blocked Tests       | 0       |
| Test Execution Progress   | 0%      |
| Overall Acceptance Status | Pending |

---

# 11. DEFECTS AND CORRECTIVE ACTIONS

Record any unexpected behavior observed during testing.

| Defect ID | Related Test | Description | Severity | Corrective Action | Retest Status |
| --------- | ------------ | ----------- | -------- | ----------------- | ------------- |
|           |              |             |          |                   |               |

### Defect Resolution Procedure

1. Identify the failed test.
2. Record the observed behavior.
3. Determine the root cause.
4. Correct the affected ladder logic.
5. Recompile the PLC program.
6. Repeat the failed test.
7. Verify that related functionality remains operational.
8. Update the defect and test execution records.

---

# 12. FINAL ACCEPTANCE CHECKLIST

- [ ] All 53 numbered test cases have been executed.
- [ ] All TC-531 subtests have been executed.
- [ ] All actual test results have been recorded.
- [ ] All failed tests have been resolved and retested.
- [ ] All blocked tests have been resolved or formally reviewed.
- [ ] Analog signal processing has been verified.
- [ ] Transmitter fault detection has been verified.
- [ ] High and low level alarms have been verified.
- [ ] Alarm hysteresis has been verified.
- [ ] Measurement control quality has been verified.
- [ ] Manual and automatic valve selection has been verified.
- [ ] Valve output limiting has been verified.
- [ ] Protective overrides have been verified.
- [ ] Analog output scaling has been verified.
- [ ] Trip recovery and restart have been verified.
- [ ] All simulation forces have been removed.
- [ ] Project documentation has been updated.
- [ ] Git changes have been committed.
- [ ] Project is ready for Phase 6.

---

# 13. CONCLUSION

Phases 5A, 5B and 5C establish the analog signal processing,
transmitter diagnostics, level alarm management and valve
control functions required for the automated tank level
control system.

Following successful execution and review of all test cases,
the system will be ready for closed-loop PID controller
implementation in Phase 6.

The project remains a simulated engineering portfolio project.

Successful simulation testing does not constitute physical
instrument calibration, hardware commissioning or validation
of an industrial safety instrumented system.

## Acceptance

| Field           | Details      |
| --------------- | ------------ |
| Overall Result  | Pending      |
| Tested By       | Damian Aluku |
| Date            |              |
| Reviewed By     |              |
| Acceptance Date |              |

---

# 14. NEXT DEVELOPMENT PHASE

## Phase 6 — PID Controller Implementation

The next development phase will include:

- Process error calculation
- Proportional control
- Integral control
- Derivative control
- PID controller configuration
- Controller output limiting
- Integral anti-windup
- Manual-to-automatic bumpless transfer
- PID tuning
- Closed-loop tank level simulation
- Controller performance testing

---

# 15. DOCUMENT REVISION HISTORY

| Version | Description                                       | Author       |
| ------- | ------------------------------------------------- | ------------ |
| 1.0     | Phase 5A analog signal processing test plan       | Damian Aluku |
| 2.0     | Added Phase 5B and Phase 5C functional test cases | Damian Aluku |

---
