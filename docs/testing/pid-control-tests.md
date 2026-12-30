# PID Controller Implementation — Test Plan and Results

## 1. Document Information

| Parameter            | Description                                |
| -------------------- | ------------------------------------------ |
| Project              | TankControlSystem                          |
| Project Title        | Instrumentation and Process Control System |
| Author               | Damian Aluku                               |
| Platform             | OpenPLC Editor                             |
| Programming Language | Ladder Diagram (LD)                        |
| Controller           | LIC-101                                    |
| Development Branch   | feat/pid-control                           |
| Document Version     | 1.0                                        |
| Test Environment     | OpenPLC Simulation                         |
| Development Phase    | 6A — Proportional Control                  |
| Test Status          | Passed — developer reported                |

---

## 2. Purpose

The purpose of this document is to verify and validate the
implementation of the proportional controller for the
automated tank level control system.

The controller calculates the appropriate inlet valve demand
based on the difference between the desired tank level and
the measured process variable.

The tests verify controller calculations, reverse controller
action, output limiting, setpoint limiting, proportional gain
response and integration with the existing valve control
and protective override logic.

---

## 3. Phase 6 Development Scope

| Phase | Description                                    | Status    |
| ----- | ---------------------------------------------- | --------- |
| 6A    | Proportional controller implementation         | Completed |
| 6B    | Integral control and PI controller             | Pending   |
| 6C    | Derivative control and complete PID controller | Pending   |
| 6D    | Anti-windup and bumpless transfer              | Pending   |
| 6E    | Dynamic tank process simulation                | Pending   |
| 6F    | Controller tuning and performance testing      | Pending   |
| 6G    | Final documentation and verification           | Pending   |

---

## 4. Controller Configuration

| Parameter                    | Value          |
| ---------------------------- | -------------- |
| Controller Tag               | LIC-101        |
| Controller Type              | Proportional   |
| Measurement Instrument       | LT-101         |
| Final Control Element        | LV-101         |
| Controller Action            | Reverse Acting |
| Normal Setpoint              | 60%            |
| Proportional Gain (Kp)       | 2.0            |
| Controller Bias              | 50%            |
| Minimum Setpoint             | 0%             |
| Maximum Setpoint             | 100%           |
| Minimum Output               | 0%             |
| Maximum Output               | 100%           |
| Configured PLC Task Interval | 100 ms         |

The initial controller gain and bias are selected for
simulation and educational purposes. Final controller
parameters will be determined during dynamic process
simulation and tuning.

---

## 5. Controller Variables

| Variable          | Data Type | Description                                 |
| ----------------- | --------- | ------------------------------------------- |
| LIC101_SP         | REAL      | Desired tank level                          |
| LIC101_SP_LIMITED | REAL      | Limited controller setpoint                 |
| LT101_PV_LIMITED  | REAL      | Limited measured tank level                 |
| LIC101_KP         | REAL      | Proportional controller gain                |
| LIC101_BIAS       | REAL      | Controller output bias                      |
| LIC101_ERROR      | REAL      | Difference between SP and PV                |
| LIC101_P_TERM     | REAL      | Proportional controller contribution        |
| LIC101_P_RAW      | REAL      | Unrestricted proportional controller output |
| PID_OUTPUT        | REAL      | Limited controller output                   |
| AUTO_MODE         | BOOL      | Manual or automatic mode selection          |
| LV101_OUTPUT      | REAL      | Final valve opening command                 |
| LV101_PERMISSIVE  | BOOL      | Valve operating permissive                  |

---

## 6. Ladder Logic Reference

| Rung | Function                      | Block | Output            |
| ---- | ----------------------------- | ----- | ----------------- |
| D01  | Setpoint limiting             | LIMIT | LIC101_SP_LIMITED |
| D02  | Process error calculation     | SUB   | LIC101_ERROR      |
| D03  | Proportional term calculation | MUL   | LIC101_P_TERM     |
| D04  | Controller bias addition      | ADD   | LIC101_P_RAW      |
| D05  | Controller output limiting    | LIMIT | PID_OUTPUT        |

All five ladder rungs have been visually reviewed and
verified using OpenPLC debugger screenshots.

---

## 7. Controller Logic

### 7.1 Setpoint Limiting

```iecst
LIC101_SP_LIMITED := LIMIT(
    0.0,
    LIC101_SP,
    100.0
);
```

### 7.2 Process Error

```iecst
LIC101_ERROR := LIC101_SP_LIMITED - LT101_PV_LIMITED;
```

### 7.3 Proportional Term

```iecst
LIC101_P_TERM := LIC101_KP * LIC101_ERROR;
```

### 7.4 Controller Bias

```iecst
LIC101_P_RAW := LIC101_BIAS + LIC101_P_TERM;
```

### 7.5 Controller Output Limiting

```iecst
PID_OUTPUT := LIMIT(
    0.0,
    LIC101_P_RAW,
    100.0
);
```

---

## 8. Test Preconditions

- [x] PLC program saved and compiled successfully.
- [x] OpenPLC simulation running.
- [x] Debugger connected.
- [x] Controller variables available for monitoring.
- [x] Analog signal processing logic available.
- [x] Valve control and protective override logic available.
- [x] Controller gain and bias configured.
- [x] Simulated process inputs available.

Testing was performed in a simulated environment.
No physical process equipment was commissioned.

---

## 9. Baseline Controller Verification

### Test Conditions

| Parameter        | Value |
| ---------------- | ----: |
| LIC101_SP        |  60.0 |
| LT101_RAW        | 13824 |
| LT101_PV_LIMITED |  50.0 |
| LIC101_KP        |   2.0 |
| LIC101_BIAS      |  50.0 |

### Expected and Observed Results

| Variable          | Expected | Observed | Status |
| ----------------- | -------: | -------: | ------ |
| LIC101_SP_LIMITED |     60.0 |     60.0 | Pass   |
| LIC101_ERROR      |     10.0 |     10.0 | Pass   |
| LIC101_P_TERM     |     20.0 |     20.0 | Pass   |
| LIC101_P_RAW      |     70.0 |     70.0 | Pass   |
| PID_OUTPUT        |     70.0 |     70.0 | Pass   |

The baseline controller calculation was independently
reviewed using the OpenPLC debugger screenshots.

---

## 10. Proportional Controller Response Tests

### Configuration

- Setpoint = 60%
- Proportional gain = 2.0
- Controller bias = 50%
- Controller output limits = 0–100%

| Test ID | Raw Input | Approx. PV | Expected Error | Expected P Term | Expected PID Output | Status |
| ------- | --------: | ---------: | -------------: | --------------: | ------------------: | ------ |
| TC-601  |         0 |         0% |             60 |             120 |                100% | Pass   |
| TC-602  |      6912 |        25% |             35 |              70 |                100% | Pass   |
| TC-603  |     13824 |        50% |             10 |              20 |                 70% | Pass   |
| TC-604  |     16589 |        60% |      Approx. 0 |       Approx. 0 |         Approx. 50% | Pass   |
| TC-605  |     20736 |        75% |            -15 |             -30 |                 20% | Pass   |
| TC-606  |     27648 |       100% |            -40 |             -80 |                  0% | Pass   |

### Results Interpretation

The developer confirmed that the proportional controller
responded correctly to changes in the measured tank level.

When the process variable decreased below the setpoint,
the controller increased its output.

When the process variable increased above the setpoint,
the controller reduced its output.

The controller output remained within the configured
0–100% limits.

### Acceptance

**Result: Pass**

---

## 11. Proportional Gain Response Tests

### Configuration

- Setpoint = 60%
- Process variable = 50%
- Process error = 10 percentage points
- Controller bias = 50%

| Test ID | Proportional Gain | Expected P Term | Expected PID Output | Status |
| ------- | ----------------: | --------------: | ------------------: | ------ |
| TC-607  |               0.0 |               0 |                 50% | Pass   |
| TC-608  |               1.0 |              10 |                 60% | Pass   |
| TC-609  |               2.0 |              20 |                 70% | Pass   |
| TC-610  |               3.0 |              30 |                 80% | Pass   |
| TC-611  |               5.0 |              50 |                100% | Pass   |

### Results Interpretation

Increasing proportional gain increased the controller's
response to a constant process error.

A proportional gain of zero resulted in an output
equal to the controller bias.

### Acceptance

**Result: Pass**

---

## 12. Setpoint Limiting Tests

| Test ID | Requested Setpoint | Expected Limited Setpoint | Status |
| ------- | -----------------: | ------------------------: | ------ |
| TC-612  |              -10.0 |                       0.0 | Pass   |
| TC-613  |              120.0 |                     100.0 | Pass   |
| TC-614  |               60.0 |                      60.0 | Pass   |

### Results Interpretation

The setpoint limiting block successfully constrained
the controller setpoint to the configured 0–100% range.

### Acceptance

**Result: Pass**

---

## 13. Controller and Valve Integration Tests

### Configuration

- Setpoint = 60%
- Process variable = 50%
- Proportional gain = 2.0
- Controller bias = 50%
- Manual valve command = 40%

| Test ID | Test Condition                                       | Expected PID_OUTPUT | Expected LV101_OUTPUT | Status |
| ------- | ---------------------------------------------------- | ------------------: | --------------------: | ------ |
| TC-615  | Automatic mode with normal permissives               |                 70% |                   70% | Pass   |
| TC-616  | Manual mode with normal permissives                  |                 70% |                   40% | Pass   |
| TC-617  | Automatic mode with high-high level switch activated |                 70% |                    0% | Pass   |

### Results Interpretation

Automatic mode correctly selected the proportional
controller output.

Manual mode correctly selected the manual valve demand.

Protective override logic successfully commanded
LV-101 closed during the simulated high-high level
condition, regardless of the controller demand.

### Acceptance

**Result: Pass**

---

## 14. Consolidated Test Results

| Test ID | Test Category                          | Status |
| ------- | -------------------------------------- | ------ |
| TC-601  | Proportional response — zero level     | Pass   |
| TC-602  | Proportional response — quarter level  | Pass   |
| TC-603  | Proportional response — midpoint       | Pass   |
| TC-604  | Proportional response — near setpoint  | Pass   |
| TC-605  | Proportional response — above setpoint | Pass   |
| TC-606  | Proportional response — full level     | Pass   |
| TC-607  | Zero proportional gain                 | Pass   |
| TC-608  | Proportional gain = 1.0                | Pass   |
| TC-609  | Proportional gain = 2.0                | Pass   |
| TC-610  | Proportional gain = 3.0                | Pass   |
| TC-611  | Proportional gain = 5.0                | Pass   |
| TC-612  | Lower setpoint limit                   | Pass   |
| TC-613  | Upper setpoint limit                   | Pass   |
| TC-614  | Normal setpoint                        | Pass   |
| TC-615  | Automatic valve control                | Pass   |
| TC-616  | Manual valve control                   | Pass   |
| TC-617  | Protective override integration        | Pass   |

---

## 15. Test Summary

| Metric                  | Result |
| ----------------------- | -----: |
| Total Planned Tests     |     17 |
| Total Executed Tests    |     17 |
| Passed                  |     17 |
| Failed                  |      0 |
| Blocked                 |      0 |
| Not Run                 |      0 |
| Test Execution Progress |   100% |
| Pass Rate               |   100% |

### Evidence Note

The successful completion of TC-601 through TC-617 was
confirmed by the project developer.

Baseline controller readings and ladder configurations
were additionally verified through debugger screenshots.

Individual measured-value logs for every functional test
have not been included in this revision.

---

## 16. Defects and Corrective Actions

| Defect ID     | Description                     | Corrective Action | Status |
| ------------- | ------------------------------- | ----------------- | ------ |
| None reported | No functional failures reported | Not applicable    | Closed |

---

## 17. Phase 6A Acceptance Checklist

- [x] Setpoint limiting implemented.
- [x] Process error calculation implemented.
- [x] Proportional gain calculation implemented.
- [x] Controller bias calculation implemented.
- [x] Controller output limiting implemented.
- [x] Reverse controller action verified.
- [x] Proportional gain response verified.
- [x] Manual and automatic mode selection verified.
- [x] Protective override integration verified.
- [x] All 17 functional tests reported passed.
- [x] Phase 6A test documentation completed.
- [ ] Confirm all temporary simulation forces removed.
- [ ] Phase 6A changes committed to Git.

---

## 18. Conclusion

The proportional controller has been successfully implemented
and tested within the TankControlSystem simulation.

The controller calculates appropriate valve demands based
on the difference between the setpoint and process variable.

The implementation satisfies the functional objectives
established for Phase 6A.

Although proportional control provides an immediate response
to process error, it may exhibit steady-state offset in
a real process operating under load.

The next development phase will introduce integral control
to address this limitation.

**Overall Phase 6A Test Result: PASS**

---

## 19. Document Revision History

| Version | Description                                                      | Author       |
| ------- | ---------------------------------------------------------------- | ------------ |
| 1.0     | Phase 6A proportional controller implementation and test results | Damian Aluku |

---

# 20. PHASE 6B — INTEGRAL CONTROL AND PI CONTROLLER

## 20.1 Objective

The objective of Phase 6B is to extend the existing
proportional controller by introducing integral control.

The implementation enables the controller to accumulate
process error over time and adjust its output accordingly.

The following functions are verified:

- Integral controller enable logic
- Integral rate calculation
- Integral contribution per PLC scan
- Positive and negative integral accumulation
- Integral contribution limiting
- Integral reset during manual operation
- Zero-error integral retention
- Zero integral gain response
- Combined proportional and integral calculation
- Controller output saturation
- Protective override integration
- Controlled restart following a trip

---

## 20.2 Controller Configuration

| Parameter                     | Value                      |
| ----------------------------- | -------------------------- |
| Controller Tag                | LIC-101                    |
| Controller Type               | Proportional-Integral (PI) |
| Controller Action             | Reverse Acting             |
| Normal Setpoint               | 60%                        |
| Proportional Gain (Kp)        | 2.0                        |
| Integral Gain (Ki)            | 0.1                        |
| Controller Bias               | 50%                        |
| Configured Task Interval      | 100 ms                     |
| Integral Calculation Interval | 0.1 seconds                |
| Minimum Integral Contribution | -100%                      |
| Maximum Integral Contribution | 100%                       |
| Minimum Controller Output     | 0%                         |
| Maximum Controller Output     | 100%                       |

The controller parameters are preliminary training values
and have not yet been optimized through dynamic process
simulation or controller tuning.

---

## 20.3 Additional Controller Variables

| Variable           | Data Type | Initial Value | Description                              |
| ------------------ | --------- | ------------: | ---------------------------------------- |
| LIC101_KI          | REAL      |           0.1 | Integral gain                            |
| LIC101_DT          | REAL      |           0.1 | Controller execution interval in seconds |
| LIC101_I_ENABLE    | BOOL      |         FALSE | Integral controller enable               |
| LIC101_I_RATE      | REAL      |           0.0 | Integral contribution per second         |
| LIC101_I_DELTA     | REAL      |           0.0 | Integral contribution per scan           |
| LIC101_I_CANDIDATE | REAL      |           0.0 | Proposed accumulated integral            |
| LIC101_I_LIMITED   | REAL      |           0.0 | Limited integral contribution            |
| LIC101_I_TERM      | REAL      |           0.0 | Stored integral contribution             |
| LIC101_PI_RAW      | REAL      |           0.0 | Unrestricted PI controller output        |

---

## 20.4 Ladder Logic Reference

| Rung | Function                            | Block           | Output             |
| ---- | ----------------------------------- | --------------- | ------------------ |
| E01  | Integral controller enable          | Series contacts | LIC101_I_ENABLE    |
| E02  | Integral rate calculation           | MUL             | LIC101_I_RATE      |
| E03  | Integral contribution per scan      | MUL             | LIC101_I_DELTA     |
| E04  | Integral accumulation               | ADD             | LIC101_I_CANDIDATE |
| E05  | Integral contribution limiting      | LIMIT           | LIC101_I_LIMITED   |
| E06  | Integral storage and reset          | SEL             | LIC101_I_TERM      |
| E07  | Combined PI controller calculation  | ADD             | LIC101_PI_RAW      |
| D05  | Modified controller output limiting | LIMIT           | PID_OUTPUT         |

All seven additional ladder rungs and the modified D05
rung have been visually reviewed using OpenPLC debugger
screenshots.

The correct execution position of C03 must also be confirmed.

---

## 20.5 Controller Execution Sequence

The PLC program executes the control logic in the
following sequence:

1. Analog signal processing — A01 to A13
2. Analog alarms and measurement quality — B01 to B10
3. Discrete control and equipment interlocks — 001 to 018
4. Valve operating permissive — C03
5. Proportional controller calculation — D01 to D04
6. Integral controller calculation — E01 to E07
7. Controller output limiting — D05
8. Manual and automatic mode selection — C01
9. Valve command limiting — C02
10. Protective override and output scaling — C04 to C07

This sequence ensures that the controller uses the
current scan's valve operating permissive.

---

## 20.6 Integral Controller Equations

### Integral Controller Enable

```iecst
LIC101_I_ENABLE := AUTO_MODE AND LV101_PERMISSIVE;
```

### Integral Rate Calculation

```iecst
LIC101_I_RATE := LIC101_KI * LIC101_ERROR;
```

### Integral Contribution Per Scan

```iecst
LIC101_I_DELTA := LIC101_I_RATE * LIC101_DT;
```

### Integral Accumulation

```iecst
LIC101_I_CANDIDATE := LIC101_I_TERM + LIC101_I_DELTA;
```

### Integral Contribution Limiting

```iecst
LIC101_I_LIMITED := LIMIT(
    -100.0,
    LIC101_I_CANDIDATE,
    100.0
);
```

### Integral Storage and Reset

```iecst
LIC101_I_TERM := SEL(
    LIC101_I_ENABLE,
    0.0,
    LIC101_I_LIMITED
);
```

### Complete PI Controller Calculation

```iecst
LIC101_PI_RAW := LIC101_P_RAW + LIC101_I_TERM;
```

### Modified Controller Output Limiting

```iecst
PID_OUTPUT := LIMIT(
    0.0,
    LIC101_PI_RAW,
    100.0
);
```

---

## 20.7 Test Preconditions

- [x] Seven additional integral controller rungs implemented.
- [x] Existing D05 rung modified.
- [x] OpenPLC simulation running.
- [x] Debugger connected.
- [x] Integral controller variables available for monitoring.
- [ ] C03 execution position confirmed.
- [ ] PLC task interval confirmed as 100 ms.
- [ ] Normal operating permissives established.
- [ ] Temporary simulation forces removed except required test inputs.

Testing must be performed in an isolated simulated
environment.

### Test Status Definitions

| Status   | Description                                                                       |
| -------- | --------------------------------------------------------------------------------- |
| Pass     | Functional test successfully completed and confirmed                              |
| Observed | Expected behavior visible in debugger screenshots; full test confirmation pending |
| Fail     | Actual behavior differs from expected behavior                                    |
| Not Run  | Functional test not yet confirmed                                                 |
| Blocked  | Test cannot be executed due to an identified limitation                           |

---

# 21. PHASE 6B FUNCTIONAL TESTS

## 21.1 Positive Integral Accumulation Tests

### Test Configuration

| Variable         | Required Value |
| ---------------- | -------------: |
| LIC101_SP        |           60.0 |
| LT101_RAW        |          13824 |
| LT101_PV_LIMITED |           50.0 |
| LIC101_KP        |            2.0 |
| LIC101_KI        |            0.1 |
| LIC101_DT        |            0.1 |
| LIC101_BIAS      |           50.0 |
| LIC101_ERROR     |           10.0 |
| LIC101_P_TERM    |           20.0 |
| LIC101_P_RAW     |           70.0 |
| LV101_PERMISSIVE |           TRUE |

### Test Procedure

1. Establish normal operating conditions.
2. Set AUTO_MODE to FALSE.
3. Confirm LIC101_I_TERM resets to 0.0.
4. Restore AUTO_MODE to TRUE.
5. Observe the integral rate and increment.
6. Monitor the accumulated integral contribution.
7. Observe controller output saturation.
8. Continue monitoring until the integral limit is reached.

### Expected Results

| Test ID | Description                        | Expected Result                                                    | Status   |
| ------- | ---------------------------------- | ------------------------------------------------------------------ | -------- |
| TC-618  | Integral rate calculation          | LIC101_I_RATE = 1.0                                                | Observed |
| TC-619  | Integral contribution per scan     | LIC101_I_DELTA = 0.1                                               | Observed |
| TC-620  | Positive integral accumulation     | After approximately 10 seconds, I term = 10.0 and PID_OUTPUT = 80% | Not Run  |
| TC-621  | Upper controller output saturation | PID_OUTPUT remains limited to 100%                                 | Observed |
| TC-622  | Upper integral contribution limit  | LIC101_I_TERM remains limited to 100.0                             | Observed |

### Expected Time-Based Response

| Elapsed Time | Integral Term | Raw PI Output | Limited PID Output |
| -----------: | ------------: | ------------: | -----------------: |
|          0 s |            0% |           70% |                70% |
|          1 s |            1% |           71% |                71% |
|          5 s |            5% |           75% |                75% |
|         10 s |           10% |           80% |                80% |
|         20 s |           20% |           90% |                90% |
|         30 s |           30% |          100% |               100% |
|         40 s |           40% |          110% |               100% |
|         60 s |           60% |          130% |               100% |
|        100 s |          100% |          170% |               100% |
|        120 s |          100% |          170% |               100% |

The expected time-based response assumes that the controller
executes once every 100 ms and that the process error
remains constant.

Minor differences caused by debugger refresh intervals,
scan execution timing and floating-point representation
are acceptable.

---

## 21.2 Manual Mode Integral Reset Test

### Test ID: TC-623

Maintain the process variable at 50% and the setpoint
at 60%.

Allow a nonzero integral contribution to accumulate
before performing the test.

### Test Action

```iecst
AUTO_MODE := FALSE;

LV101_MANUAL := 40.0;
```

### Expected Results

| Variable        | Expected Value |
| --------------- | -------------: |
| LIC101_I_ENABLE |          FALSE |
| LIC101_I_TERM   |            0.0 |
| LIC101_P_RAW    |           70.0 |
| LIC101_PI_RAW   |           70.0 |
| PID_OUTPUT      |           70.0 |
| LV101_SELECTED  |           40.0 |
| LV101_OUTPUT    |           40.0 |
| LV101_RAW_OUT   |          11059 |

### Acceptance Criteria

- Integral accumulation is disabled.
- Stored integral contribution resets to zero.
- The controller continues calculating its proportional demand.
- The final valve command follows the manual demand when
  all operating permissives are satisfied.

**Test Status: Not Run**

---

## 21.3 Negative Integral Accumulation Tests

### Test Configuration

| Variable         | Required Value |
| ---------------- | -------------: |
| LIC101_SP        |           60.0 |
| LT101_RAW        |          20736 |
| LT101_PV_LIMITED |           75.0 |
| LIC101_KP        |            2.0 |
| LIC101_KI        |            0.1 |
| LIC101_DT        |            0.1 |
| LIC101_BIAS      |           50.0 |

### Test Procedure

1. Switch to manual mode.
2. Confirm the integral contribution resets to zero.
3. Set LT101_RAW to 20736.
4. Confirm the measured level is 75%.
5. Establish normal operating permissives.
6. Restore automatic mode.
7. Monitor negative integral accumulation.
8. Continue the test until the lower integral limit is reached.

### Expected Controller Calculations

| Variable       | Expected Value |
| -------------- | -------------: |
| LIC101_ERROR   |          -15.0 |
| LIC101_P_TERM  |          -30.0 |
| LIC101_P_RAW   |           20.0 |
| LIC101_I_RATE  |           -1.5 |
| LIC101_I_DELTA |          -0.15 |

### Functional Test Cases

| Test ID | Description                        | Expected Result                                   | Status  |
| ------- | ---------------------------------- | ------------------------------------------------- | ------- |
| TC-624  | Negative integral accumulation     | Integral decreases by approximately 0.15 per scan | Not Run |
| TC-625  | Lower controller output saturation | PID_OUTPUT reaches and remains limited to 0%      | Not Run |
| TC-626  | Lower integral contribution limit  | LIC101_I_TERM remains limited to -100.0           | Not Run |

### Expected Time-Based Response

| Elapsed Time | Integral Term | Raw PI Output | Limited PID Output |
| -----------: | ------------: | ------------: | -----------------: |
|          0 s |            0% |           20% |                20% |
|          5 s |         -7.5% |         12.5% |              12.5% |
|         10 s |          -15% |            5% |                 5% |
|         15 s |        -22.5% |         -2.5% |                 0% |
|         20 s |          -30% |          -10% |                 0% |
|         40 s |          -60% |          -40% |                 0% |
|         60 s |          -90% |          -70% |                 0% |
|         70 s |         -100% |          -80% |                 0% |

---

## 21.4 Zero Process Error Test

### Test ID: TC-627

### Objective

Verify that the integral controller retains its previously
accumulated contribution when the process error becomes zero.

### Test Procedure

1. Reset the integral contribution using manual mode.
2. Establish a positive process error.
3. Restore automatic mode.
4. Allow a nonzero integral contribution to accumulate.
5. Keep automatic mode enabled.
6. Change the setpoint to 50%.
7. Maintain LT101_RAW at 13824.
8. Observe the controller variables.

### Expected Results

| Variable         | Expected Value                      |
| ---------------- | ----------------------------------- |
| LIC101_SP        | 50.0                                |
| LT101_PV_LIMITED | 50.0                                |
| LIC101_ERROR     | 0.0                                 |
| LIC101_P_TERM    | 0.0                                 |
| LIC101_I_RATE    | 0.0                                 |
| LIC101_I_DELTA   | 0.0                                 |
| LIC101_I_TERM    | Previous accumulated value retained |

### Acceptance Criteria

The integral contribution remains constant when the
process error is zero, provided integral control remains
enabled.

**Test Status: Not Run**

---

## 21.5 Zero Integral Gain Test

### Test ID: TC-628

### Objective

Verify that a zero integral gain prevents further
integral accumulation without automatically resetting
the previously stored integral term.

### Test Procedure

1. Establish automatic mode.
2. Confirm all operating permissives are satisfied.
3. Allow a nonzero integral contribution to accumulate.
4. Set LIC101_KI to 0.0.
5. Monitor the integral controller variables.

### Expected Results

| Variable       | Expected Value                      |
| -------------- | ----------------------------------- |
| LIC101_KI      | 0.0                                 |
| LIC101_I_RATE  | 0.0                                 |
| LIC101_I_DELTA | 0.0                                 |
| LIC101_I_TERM  | Previous accumulated value retained |

Restore LIC101_KI to 0.1 following the test.

**Test Status: Not Run**

---

## 21.6 Protective Override Integration Test

### Test ID: TC-629

### Objective

Verify that an active protective trip prevents integral
accumulation and commands the inlet control valve closed.

### Test Preconditions

- AUTO_MODE = TRUE
- LV101_PERMISSIVE = TRUE
- LIC101_I_TERM contains a nonzero accumulated value.
- LSHH101 = FALSE
- INLET_TRIP = FALSE

### Test Action

Activate the simulated high-high level switch:

```iecst
LSHH101 := TRUE;
```

### Expected Results

| Variable         | Expected Value |
| ---------------- | -------------- |
| INLET_TRIP       | TRUE           |
| XV101_CMD        | FALSE          |
| LV101_PERMISSIVE | FALSE          |
| LIC101_I_ENABLE  | FALSE          |
| LIC101_I_TERM    | 0.0            |
| LV101_OUTPUT     | 0.0            |
| LV101_RAW_OUT    | 0              |

### Acceptance Criteria

Protective logic takes priority over the PI controller.

The integral contribution resets to zero and the inlet
control valve is commanded closed.

**Test Status: Not Run**

---

## 21.7 Controlled Restart Test

### Test ID: TC-630

### Objective

Verify that integral accumulation resumes only after
the trip has been properly reset and all required
operating permissives have been restored.

### Test Procedure

1. Clear the simulated high-high level condition.
2. Confirm the inlet trip remains latched.
3. Confirm the integral controller remains disabled.
4. Perform the normal trip reset procedure.
5. Confirm the valve remains closed before system restart.
6. Issue a new system enable rising edge.
7. Confirm all operating permissives are satisfied.
8. Maintain automatic mode.
9. Observe the integral contribution.

### Expected Results

| Condition                                  | Integral Enable | Integral Contribution                    | Valve Command             |
| ------------------------------------------ | --------------- | ---------------------------------------- | ------------------------- |
| Active trip                                | FALSE           | 0.0                                      | 0%                        |
| Trip cause cleared but trip latched        | FALSE           | 0.0                                      | 0%                        |
| Trip reset but restart pending             | FALSE           | 0.0                                      | 0%                        |
| Normal restart with automatic mode enabled | TRUE            | Accumulation resumes if error is nonzero | Follows limited PI demand |

**Test Status: Not Run**

---

# 22. DEBUGGER OBSERVATIONS

The following values were observed during Phase 6B
ladder logic verification.

| Variable           | Expected Value | Observed Value | Result                      |
| ------------------ | -------------: | -------------: | --------------------------- |
| LIC101_ERROR       |           10.0 |           10.0 | Match                       |
| LIC101_KI          |            0.1 |            0.1 | Match                       |
| LIC101_DT          |            0.1 |            0.1 | Match                       |
| LIC101_I_ENABLE    |           TRUE |           TRUE | Match                       |
| LIC101_I_RATE      |            1.0 |            1.0 | Match                       |
| LIC101_I_DELTA     |            0.1 |            0.1 | Match                       |
| LIC101_I_CANDIDATE |          100.1 |     100.099998 | Match within REAL precision |
| LIC101_I_LIMITED   |          100.0 |          100.0 | Match                       |
| LIC101_I_TERM      |          100.0 |          100.0 | Match                       |
| LIC101_P_RAW       |           70.0 |           70.0 | Match                       |
| LIC101_PI_RAW      |          170.0 |          170.0 | Match                       |
| PID_OUTPUT         |          100.0 |          100.0 | Match                       |

The debugger observations demonstrate that the integral
controller calculations and output limiting behave as
expected under the displayed operating condition.

The minor difference between 100.1 and 100.099998 is
consistent with floating-point representation using
the REAL data type.

---

# 23. INTEGRAL WINDUP OBSERVATION

During the preliminary PI controller simulation, the
process variable remained at 50% while the setpoint
remained at 60%.

This resulted in a persistent positive process error.

The integral controller continued accumulating until
its contribution reached the configured upper limit.

### Observed Controller Contributions

| Component              | Value |
| ---------------------- | ----: |
| Controller Bias        |   50% |
| Proportional Term      |   20% |
| Integral Term          |  100% |
| Unrestricted PI Output |  170% |
| Limited PID Output     |  100% |

Although the final controller output remained limited to
100%, the integral contribution continued accumulating
beyond the point at which output saturation began.

This behavior is known as integral windup.

The preliminary integral limiter prevents unbounded
accumulation but does not completely eliminate windup.

A more comprehensive saturation-aware anti-windup
strategy will be implemented during Phase 6D.

---

# 24. PHASE 6B TEST EXECUTION RECORD

| Test ID | Description                        | Actual Result / Evidence                    | Status   |
| ------- | ---------------------------------- | ------------------------------------------- | -------- |
| TC-618  | Integral rate calculation          | 1.0 observed in debugger                    | Observed |
| TC-619  | Integral increment calculation     | 0.1 observed in debugger                    | Observed |
| TC-620  | Positive integral accumulation     | Pending                                     | Not Run  |
| TC-621  | Upper controller output saturation | PID_OUTPUT = 100.0 with raw demand of 170.0 | Observed |
| TC-622  | Upper integral contribution limit  | Integral term = 100.0                       | Observed |
| TC-623  | Manual mode integral reset         | Pending                                     | Not Run  |
| TC-624  | Negative integral accumulation     | Pending                                     | Not Run  |
| TC-625  | Lower controller output saturation | Pending                                     | Not Run  |
| TC-626  | Lower integral contribution limit  | Pending                                     | Not Run  |
| TC-627  | Zero process error retention       | Pending                                     | Not Run  |
| TC-628  | Zero integral gain response        | Pending                                     | Not Run  |
| TC-629  | Protective override integration    | Pending                                     | Not Run  |
| TC-630  | Controlled restart                 | Pending                                     | Not Run  |

---

# 25. CONSOLIDATED PID TEST SUMMARY

## 25.1 Results by Development Phase

| Phase                           | Planned | Passed | Observed | Failed | Not Run |
| ------------------------------- | ------: | -----: | -------: | -----: | ------: |
| Phase 6A — Proportional Control |      17 |     17 |        0 |      0 |       0 |
| Phase 6B — Integral Control     |      13 |      0 |        4 |      0 |       9 |
| **Total**                       |  **30** | **17** |    **4** |  **0** |   **9** |

The Phase 6A results were confirmed by the project developer.

Four Phase 6B test behaviors were observed through debugger
screenshots. Full functional acceptance remains pending.

Update the test statuses and summary after completing
and confirming all outstanding functional tests.

---

# 26. DEFECTS AND ENGINEERING IMPROVEMENTS

| Reference | Observation                                              | Proposed Action                                             | Status  |
| --------- | -------------------------------------------------------- | ----------------------------------------------------------- | ------- |
| IMP-601   | Integral accumulation continues during output saturation | Implement saturation-aware anti-windup in Phase 6D          | Planned |
| IMP-602   | Integral contribution resets during manual operation     | Implement output tracking and bumpless transfer in Phase 6D | Planned |
| IMP-603   | Controller gains are preliminary training values         | Perform controller tuning in Phase 6F                       | Planned |

These observations represent planned engineering
improvements rather than failures of the preliminary
Phase 6B implementation.

---

# 27. PHASE 6B ACCEPTANCE CHECKLIST

- [x] Integral controller enable logic implemented.
- [x] Integral rate calculation implemented.
- [x] Integral contribution per scan implemented.
- [x] Integral accumulation implemented.
- [x] Integral contribution limiting implemented.
- [x] Integral storage and reset implemented.
- [x] Combined PI controller calculation implemented.
- [x] Controller output limiting modified.
- [x] Ladder logic implementation visually verified.
- [x] Positive integral rate observed.
- [x] Integral increment observed.
- [x] Upper controller output saturation observed.
- [x] Upper integral contribution limit observed.
- [ ] Positive time-based accumulation verified.
- [ ] Negative integral accumulation verified.
- [ ] Lower controller output saturation verified.
- [ ] Lower integral contribution limit verified.
- [ ] Manual mode integral reset verified.
- [ ] Zero process error retention verified.
- [ ] Zero integral gain response verified.
- [ ] Protective override integration verified.
- [ ] Controlled restart verified.
- [ ] C03 execution position confirmed.
- [ ] All 13 Phase 6B tests confirmed passed.
- [ ] Initial controller settings restored.
- [ ] Temporary simulation forces removed.
- [ ] Phase 6B changes committed to Git.

**Phase 6B Status: Implementation Verified — Functional Acceptance Pending**

---

# 28. PHASE 6B CONCLUSION

The preliminary proportional-integral controller has been
successfully implemented within the TankControlSystem
simulation.

The implementation introduces an accumulated integral
contribution in addition to the existing proportional
controller calculation.

Debugger observations demonstrate correct integral
rate calculation, scan-based accumulation, integral
limiting and controller output saturation.

The implementation provides the foundation for introducing
derivative control and advanced PID control features.

Final acceptance of Phase 6B requires successful completion
and confirmation of all 13 functional test cases.

The project remains an educational simulation and is not
a validated industrial safety or process control system.

---

# 29. UPDATED DOCUMENT REVISION HISTORY

| Version | Description                                                                 | Author       |
| ------- | --------------------------------------------------------------------------- | ------------ |
| 1.0     | Phase 6A proportional controller test results                               | Damian Aluku |
| 1.1     | Added Phase 6B integral controller implementation and functional test cases | Damian Aluku |

---

---

# 30. PHASE 6C — DERIVATIVE CONTROL AND COMPLETE PID CONTROLLER

## 30.1 Objective

The objective of Phase 6C is to extend the existing
proportional-integral controller by introducing filtered
derivative control.

Derivative action responds to changes in the measured
process variable and provides an additional corrective
contribution to the controller output.

The implementation uses derivative-on-measurement to
reduce derivative kick caused by changes in the setpoint.

The following functions are verified:

- Derivative controller readiness
- Process variable difference calculation
- Derivative rate calculation
- Raw derivative contribution
- First-order derivative filtering
- Derivative storage and reset
- Previous process variable storage
- Previous controller enable storage
- Derivative kick prevention
- Complete PID controller calculation
- Controller output limiting
- Protective override integration

---

## 30.2 Controller Configuration

| Parameter | Value |
|---|---|
| Controller Tag | LIC-101 |
| Controller Type | PID |
| Controller Action | Reverse Acting |
| Derivative Method | Derivative on Measurement |
| Normal Setpoint | 60% |
| Proportional Gain (Kp) | 2.0 |
| Integral Gain (Ki) | 0.1 |
| Derivative Gain (Kd) | 0.5 |
| Derivative Filter Coefficient | 0.2 |
| Controller Bias | 50% |
| PLC Task Interval | 100 ms |
| Calculation Interval | 0.1 seconds |
| Minimum Controller Output | 0% |
| Maximum Controller Output | 100% |

Controller gains and filtering parameters remain
preliminary training values, pending dynamic process
simulation and controller tuning.

---

## 30.3 Additional Controller Variables

| Variable | Type | Initial Value | Description |
|---|---|---:|---|
| LIC101_KD | REAL | 0.5 | Derivative gain |
| LIC101_D_ALPHA | REAL | 0.2 | Derivative filter coefficient |
| LIC101_D_READY | BOOL | FALSE | Derivative controller readiness |
| LIC101_D_PREV_ENABLE | BOOL | FALSE | Previous controller enable state |
| LIC101_D_PV_PREV | REAL | 50.0 | Previous process measurement |
| LIC101_D_PV_DIFF | REAL | 0.0 | Previous measurement minus current measurement |
| LIC101_D_RATE | REAL | 0.0 | Measurement difference per second |
| LIC101_D_RAW | REAL | 0.0 | Unfiltered derivative contribution |
| LIC101_D_FILTER_ERR | REAL | 0.0 | Derivative filter difference |
| LIC101_D_FILTER_DELTA | REAL | 0.0 | Derivative filter increment |
| LIC101_D_CANDIDATE | REAL | 0.0 | Proposed filtered derivative contribution |
| LIC101_D_TERM | REAL | 0.0 | Stored filtered derivative contribution |
| LIC101_PID_RAW | REAL | 0.0 | Combined unrestricted PID output |

---

## 30.4 Ladder Logic Reference

| Rung | Function | Block | Output |
|---|---|---|---|
| F01 | Derivative controller readiness | Series contacts | LIC101_D_READY |
| F02 | Process variable difference | SUB | LIC101_D_PV_DIFF |
| F03 | Derivative rate calculation | DIV | LIC101_D_RATE |
| F04 | Raw derivative contribution | MUL | LIC101_D_RAW |
| F05 | Derivative filter difference | SUB | LIC101_D_FILTER_ERR |
| F06 | Derivative filter increment | MUL | LIC101_D_FILTER_DELTA |
| F07 | Filtered derivative calculation | ADD | LIC101_D_CANDIDATE |
| F08 | Derivative contribution storage and reset | SEL | LIC101_D_TERM |
| F09 | Complete PID calculation | ADD | LIC101_PID_RAW |
| F10 | Previous process variable storage | MOVE | LIC101_D_PV_PREV |
| F11 | Previous controller enable storage | Contact and coil | LIC101_D_PREV_ENABLE |
| D05 | Modified controller output limiting | LIMIT | PID_OUTPUT |

All 11 additional ladder rungs and the modified D05
rung have been visually reviewed and verified using
OpenPLC debugger screenshots.

---

## 30.5 Derivative Controller Equations

### Derivative Controller Readiness

```iecst
LIC101_D_READY := LIC101_I_ENABLE
                  AND LIC101_D_PREV_ENABLE;
```

### Process Variable Difference

```iecst
LIC101_D_PV_DIFF := LIC101_D_PV_PREV
                    - LT101_PV_LIMITED;
```

### Derivative Rate

```iecst
LIC101_D_RATE := LIC101_D_PV_DIFF / LIC101_DT;
```

### Raw Derivative Contribution

```iecst
LIC101_D_RAW := LIC101_KD * LIC101_D_RATE;
```

### Derivative Filter Difference

```iecst
LIC101_D_FILTER_ERR := LIC101_D_RAW - LIC101_D_TERM;
```

### Derivative Filter Increment

```iecst
LIC101_D_FILTER_DELTA := LIC101_D_ALPHA
                        * LIC101_D_FILTER_ERR;
```

### Filtered Derivative Calculation

```iecst
LIC101_D_CANDIDATE := LIC101_D_TERM
                      + LIC101_D_FILTER_DELTA;
```

### Derivative Contribution Storage and Reset

```iecst
LIC101_D_TERM := SEL(
    LIC101_D_READY,
    0.0,
    LIC101_D_CANDIDATE
);
```

### Complete PID Controller Calculation

```iecst
LIC101_PID_RAW := LIC101_PI_RAW + LIC101_D_TERM;
```

### Previous Process Variable Storage

```iecst
LIC101_D_PV_PREV := LT101_PV_LIMITED;
```

### Previous Controller Enable Storage

```iecst
LIC101_D_PREV_ENABLE := LIC101_I_ENABLE;
```

### Controller Output Limiting

```iecst
PID_OUTPUT := LIMIT(
    0.0,
    LIC101_PID_RAW,
    100.0
);
```

---

## 30.6 Test Preconditions

- [x] All 11 derivative controller rungs implemented.
- [x] Existing D05 rung modified.
- [x] OpenPLC simulation running.
- [x] Debugger connected.
- [x] Derivative controller variables available.
- [x] Controller configuration established.
- [x] Functional tests completed, as reported by the developer.

Testing was performed in a simulated environment.

Integral gain was temporarily set to zero where required
to isolate and verify derivative behavior.

---

# 31. PHASE 6C FUNCTIONAL TESTS

## 31.1 Controller Readiness Tests

| Test ID | Description | Test Condition | Expected Result | Status |
|---|---|---|---|---|
| TC-631 | Derivative disabled in manual mode | AUTO_MODE = FALSE | D_READY = FALSE; D_TERM = 0.0 | Pass |
| TC-632 | Derivative readiness in automatic mode | Automatic mode enabled, permissives satisfied and PV stable at 50% | D_READY becomes TRUE after two consecutive enabled scans; D_TERM settles near zero | Pass |

### Results Interpretation

The derivative controller correctly responds to controller
enable conditions.

Derivative action remains disabled during manual operation
and the first enabled automatic scan.

**Result: Pass**

---

## 31.2 Rising Process Variable Tests

### Test Configuration

| Variable | Value |
|---|---:|
| LIC101_KD | 0.5 |
| LIC101_KI | 0.0 |
| LIC101_D_ALPHA | 0.2 |
| LIC101_DT | 0.1 |
| Previous Process Variable | 50% |
| New Process Variable | 75% |

### Test Action

Change LT101_RAW from 13824 to 20736.

### Theoretical First-Scan Results

| Variable | Expected Value |
|---|---:|
| LIC101_D_PV_DIFF | -25.0 |
| LIC101_D_RATE | -250.0 |
| LIC101_D_RAW | -125.0 |
| LIC101_D_FILTER_ERR | -125.0 |
| LIC101_D_FILTER_DELTA | -25.0 |
| LIC101_D_CANDIDATE | -25.0 |
| LIC101_D_TERM | -25.0 |

### Functional Results

| Test ID | Description | Expected Behavior | Status |
|---|---|---|---|
| TC-633 | Rising process variable response | Negative derivative contribution | Pass |
| TC-634 | Derivative filtering | Filtered derivative contribution attenuates the raw derivative response | Pass |

The exact first-scan values above are theoretical
acceptance references.

Successful functional behavior was confirmed by the
developer. Individual high-resolution transient logs
were not included in this document revision.

**Result: Pass**

---

## 31.3 Falling Process Variable Tests

### Test Configuration

| Parameter | Value |
|---|---:|
| Previous Process Variable | 75% |
| New Process Variable | 50% |
| Derivative Gain | 0.5 |
| Filter Coefficient | 0.2 |
| Calculation Interval | 0.1 seconds |

### Test Action

Allow the derivative contribution to settle near zero.

Change LT101_RAW from 20736 to 13824.

### Theoretical First-Scan Results

| Variable | Expected Value |
|---|---:|
| LIC101_D_PV_DIFF | 25.0 |
| LIC101_D_RATE | 250.0 |
| LIC101_D_RAW | 125.0 |
| LIC101_D_TERM | 25.0 |

### Functional Results

| Test ID | Description | Expected Behavior | Status |
|---|---|---|---|
| TC-635 | Falling process variable response | Positive derivative contribution | Pass |
| TC-636 | Derivative filter decay | Derivative contribution gradually returns toward zero when PV becomes constant | Pass |

### Expected Derivative Filter Decay

| PLC Scan | Rising PV Contribution | Falling PV Contribution |
|---:|---:|---:|
| 1 | -25.0 | 25.0 |
| 2 | -20.0 | 20.0 |
| 3 | -16.0 | 16.0 |
| 4 | -12.8 | 12.8 |
| 5 | -10.24 | 10.24 |
| 10 | -3.3554 | 3.3554 |
| 20 | -0.3603 | 0.3603 |
| 30 | -0.0387 | 0.0387 |

These values represent the expected mathematical
response of the implemented first-order filter.

**Result: Pass**

---

## 31.4 Derivative Kick Prevention Test

### Test ID: TC-637

### Objective

Verify that changing the controller setpoint does not
produce a direct derivative response when the measured
process variable remains unchanged.

### Test Configuration

- Process variable = 50%
- Initial setpoint = 60%
- New setpoint = 70%
- Proportional gain = 2.0
- Integral gain = 0.0
- Controller bias = 50%
- Initial integral and derivative terms = 0.0

### Expected Results

| Parameter | Before Setpoint Change | After Setpoint Change |
|---|---:|---:|
| Setpoint | 60% | 70% |
| Process Variable | 50% | 50% |
| Process Error | 10 | 20 |
| Proportional Term | 20% | 40% |
| Derivative Term | 0% | 0% |
| PID Output | 70% | 90% |

### Results Interpretation

The derivative controller responded to changes in the
measured process variable rather than changes in the
controller setpoint.

No direct derivative kick was reported.

**Result: Pass**

---

## 31.5 Manual Mode Derivative Reset Test

### Test ID: TC-638

### Objective

Verify that derivative action is disabled during manual
controller operation.

### Test Procedure

1. Establish automatic operation.
2. Introduce a nonzero derivative contribution.
3. Switch the controller to manual mode.
4. Monitor the derivative readiness and stored contribution.

### Expected Results

| Variable | Expected Value |
|---|---|
| AUTO_MODE | FALSE |
| LIC101_I_ENABLE | FALSE |
| LIC101_D_READY | FALSE |
| LIC101_D_PREV_ENABLE | FALSE after state storage |
| LIC101_D_TERM | 0.0 |

**Result: Pass**

---

## 31.6 Protective Override Integration Test

### Test ID: TC-639

### Test Action

Activate the simulated high-high level switch during
automatic controller operation.

### Expected Results

| Variable | Expected Value |
|---|---|
| LSHH101 | TRUE |
| INLET_TRIP | TRUE |
| XV101_CMD | FALSE |
| LV101_PERMISSIVE | FALSE |
| LIC101_I_ENABLE | FALSE |
| LIC101_D_READY | FALSE |
| LIC101_D_TERM | 0.0 |
| LV101_OUTPUT | 0.0 |
| LV101_RAW_OUT | 0 |

### Acceptance Criteria

Protective override logic takes priority over the PID
controller demand.

Derivative accumulation and storage are reset when
automatic controller operation becomes unavailable.

**Result: Pass**

---

## 31.7 Controlled Controller Restart Test

### Test ID: TC-640

### Objective

Verify correct derivative initialization following
a protective trip and controlled system restart.

### Expected Results

| Operating Condition | D_READY | Derivative Behavior |
|---|---|---|
| Active inlet trip | FALSE | Reset to zero |
| Trip cause cleared but trip latched | FALSE | Remains zero |
| Trip reset but restart pending | FALSE | Remains zero |
| First enabled automatic scan | FALSE | Remains zero |
| Second consecutive enabled scan | TRUE | Normal derivative calculation resumes |

### Results Interpretation

The previous-controller-enable storage prevents
derivative action during the first enabled scan.

Previous process variable storage ensures that the
controller uses the correct measurement history.

**Result: Pass**

---

## 31.8 Zero Derivative Gain Test

### Test ID: TC-641

### Test Procedure

1. Allow the stored derivative contribution to settle
   at approximately zero.
2. Set LIC101_KD to 0.0.
3. Introduce a process variable change.
4. Observe the raw and filtered derivative contributions.

### Expected Results

| Variable | Expected Value |
|---|---:|
| LIC101_KD | 0.0 |
| LIC101_D_RAW | 0.0 |
| LIC101_D_TERM | Approximately 0.0 |

Restore LIC101_KD to 0.5 following testing.

**Result: Pass**

---

## 31.9 Complete PID Output Limiting Test

### Test ID: TC-642

### Objective

Verify that the combined proportional, integral and
derivative controller demand remains within the
configured output range after final output limiting.

### Expected Results

| Unrestricted PID Demand | Expected PID_OUTPUT |
|---:|---:|
| -20.0% | 0% |
| 0.0% | 0% |
| 50.0% | 50% |
| 100.0% | 100% |
| 170.5% | 100% |

### Debugger Verification

The following operating condition was observed directly:

| Variable | Observed Value |
|---|---:|
| LIC101_PID_RAW | 170.5 |
| Lower Output Limit | 0.0 |
| Upper Output Limit | 100.0 |
| PID_OUTPUT | 100.0 |

The controller output limiting block produced the
expected result during upper output saturation.

The remaining functional conditions were confirmed
by the project developer.

**Result: Pass**

---

# 32. DEBUGGER VERIFICATION RECORD

## 32.1 Stable Measurement Condition

| Variable | Expected | Observed | Result |
|---|---:|---:|---|
| LT101_PV_LIMITED | 50.0 | 50.0 | Match |
| LIC101_D_PV_PREV | 50.0 | 50.0 | Match |
| LIC101_D_PV_DIFF | 0.0 | 0.0 | Match |
| LIC101_DT | 0.1 | 0.1 | Match |
| LIC101_KD | 0.5 | 0.5 | Match |
| LIC101_D_ALPHA | 0.2 | 0.2 | Match |
| LIC101_D_RATE | 0.0 | 0.0 | Match |
| LIC101_D_RAW | 0.0 | 0.0 | Match |
| LIC101_D_FILTER_ERR | 0.0 | 0.0 | Match |
| LIC101_D_FILTER_DELTA | 0.0 | 0.0 | Match |
| LIC101_D_CANDIDATE | 0.0 | 0.0 | Match |
| LIC101_D_TERM | 0.0 | 0.0 | Match |
| LIC101_PI_RAW | 70.0 | 70.0 | Match |
| LIC101_PID_RAW | 70.0 | 70.0 | Match |

## 32.2 Saturated Controller Condition

| Variable | Expected | Observed | Status |
|---|---:|---:|---|
| LIC101_PID_RAW | 170.5 | 170.5 | Pass |
| PID_OUTPUT | 100.0 | 100.0 | Pass |

---

# 33. PHASE 6C TEST EXECUTION RECORD

| Test ID | Description | Evidence | Status |
|---|---|---|---|
| TC-631 | Derivative disabled in manual mode | Developer confirmation and debugger observation | Pass |
| TC-632 | Derivative readiness in automatic mode | Developer confirmation | Pass |
| TC-633 | Rising process variable | Developer confirmation | Pass |
| TC-634 | Derivative filtering | Developer confirmation | Pass |
| TC-635 | Falling process variable | Developer confirmation | Pass |
| TC-636 | Derivative filter decay | Developer confirmation | Pass |
| TC-637 | Derivative kick prevention | Developer confirmation | Pass |
| TC-638 | Manual mode derivative reset | Developer confirmation | Pass |
| TC-639 | Protective override integration | Developer confirmation | Pass |
| TC-640 | Controlled controller restart | Developer confirmation | Pass |
| TC-641 | Zero derivative gain | Developer confirmation | Pass |
| TC-642 | Complete PID output limiting | Developer confirmation and debugger screenshot | Pass |

---

# 34. PHASE 6C TEST SUMMARY

| Metric | Result |
|---|---:|
| Total Planned Tests | 12 |
| Total Executed Tests | 12 |
| Passed | 12 |
| Failed | 0 |
| Blocked | 0 |
| Not Run | 0 |
| Execution Progress | 100% |
| Reported Pass Rate | 100% |

All 12 Phase 6C functional tests were reported as
successfully completed by the project developer.

Ladder logic configuration and selected steady-state
debugger values were independently reviewed through
screenshots.

Individual transient data logs have not been included
in this document revision.

**Overall Phase 6C Test Result: PASS**

---

# 35. CONSOLIDATED PID TEST COVERAGE

| Phase | Test Case Range | Planned |
|---|---|---:|
| Phase 6A — Proportional Control | TC-601 to TC-617 | 17 |
| Phase 6B — Integral Control | TC-618 to TC-630 | 13 |
| Phase 6C — Derivative Control | TC-631 to TC-642 | 12 |
| **Total** | **TC-601 to TC-642** | **42** |

Retain the actual execution statuses recorded in the
Phase 6A and Phase 6B sections when calculating the
overall PID test pass rate.

---

# 36. ENGINEERING OBSERVATIONS AND IMPROVEMENTS

| Reference | Observation | Proposed Engineering Improvement |
|---|---|---|
| IMP-601 | Integral accumulation continues during saturation | Implement saturation-aware anti-windup |
| IMP-602 | Integral contribution resets during manual mode | Implement bumpless mode transfer |
| IMP-603 | Controller gains are preliminary | Perform dynamic process tuning |
| IMP-604 | Derivative response depends on measurement quality and scan interval | Verify measurement filtering and timing during dynamic simulation |

These improvements will be addressed in subsequent
development phases.

---

# 37. PHASE 6C ACCEPTANCE CHECKLIST

- [x] Derivative controller readiness implemented.
- [x] Process variable difference calculation implemented.
- [x] Derivative rate calculation implemented.
- [x] Raw derivative contribution implemented.
- [x] First-order derivative filter implemented.
- [x] Derivative storage and reset implemented.
- [x] Previous process variable storage implemented.
- [x] Previous controller enable storage implemented.
- [x] Complete PID calculation implemented.
- [x] Controller output limiting modified.
- [x] All Phase 6C ladder rungs visually verified.
- [x] Rising process variable response verified.
- [x] Falling process variable response verified.
- [x] Derivative filtering verified.
- [x] Derivative kick prevention verified.
- [x] Manual mode derivative reset verified.
- [x] Protective override integration verified.
- [x] Controlled restart verified.
- [x] Zero derivative gain response verified.
- [x] Controller output limiting verified.
- [x] All 12 Phase 6C tests reported passed.
- [x] Phase 6C test documentation completed.
- [ ] Initial controller settings restored and confirmed.
- [ ] Simulation forces removed and confirmed.
- [ ] Phase 6C changes committed to Git.

**Phase 6C Status: Functional Tests Passed — Developer Confirmed**

---

# 38. CONCLUSION

The complete proportional-integral-derivative controller
has been implemented within the TankControlSystem
simulation.

The controller combines proportional correction,
integral accumulation and filtered derivative action
to calculate the inlet control valve demand.

The implementation introduces derivative-on-measurement,
derivative filtering, controlled initialization and
protective override integration.

All 12 Phase 6C functional tests were reported passed.

The PLC controller is now ready for the introduction
of integral anti-windup and bumpless mode transfer.

The project remains a simulated educational control
system and is not a validated industrial safety system.

---

# 39. DOCUMENT REVISION HISTORY

| Version | Description | Author |
|---|---|---|
| 1.0 | Phase 6A proportional controller and test results | Damian Aluku |
| 1.1 | Phase 6B integral controller and functional tests | Damian Aluku |
| 1.2 | Phase 6C derivative controller and completed functional tests | Damian Aluku |

---

---

# 40. PHASE 6D — INTEGRAL ANTI-WINDUP AND BUMPLESS TRANSFER

## 40.1 Objective

The objective of Phase 6D is to improve the existing PID
controller by introducing dynamic integral limiting,
saturation-aware anti-windup and bumpless operating
mode transfer.

The following functions are verified:

- Manual demand limiting
- Combined bias, proportional and derivative calculation
- Dynamic lower integral limit
- Dynamic upper integral limit
- Positive saturation anti-windup
- Negative saturation anti-windup
- Recovery from controller saturation
- Manual-mode integral tracking
- Manual-to-automatic bumpless transfer
- Automatic-to-manual command tracking
- Protective integral reset
- Controlled controller restart
- Regression testing of existing controller functions

---

## 40.2 Additional Controller Variables

| Variable | Type | Description |
|---|---|---|
| LIC101_MAN_LIMITED | REAL | Limited manual valve demand |
| LIC101_PD_BASE | REAL | Combined bias, proportional and derivative contribution |
| LIC101_I_MIN | REAL | Dynamic lower integral limit |
| LIC101_I_MAX | REAL | Dynamic upper integral limit |
| LIC101_I_MAN_TRACK | REAL | Manual-mode integral tracking value |
| LIC101_I_AUTO_TRACK | REAL | Automatic transfer initialization value |
| LIC101_I_AUTO_SEL | REAL | Selected automatic integral contribution |
| LIC101_I_MODE_SEL | REAL | Selected operating-mode integral contribution |

---

## 40.3 Ladder Logic Reference

| Rung | Function | Block | Output |
|---|---|---|---|
| G01 | Manual demand limiting | LIMIT | LIC101_MAN_LIMITED |
| G02 | Combined bias, P and D calculation | ADD | LIC101_PD_BASE |
| G03 | Dynamic lower integral limit | SUB | LIC101_I_MIN |
| G04 | Dynamic upper integral limit | SUB | LIC101_I_MAX |
| G05 | Manual-mode integral tracking | SUB | LIC101_I_MAN_TRACK |
| G06 | Automatic transfer initialization | SUB | LIC101_I_AUTO_TRACK |
| G07 | Automatic integral selection | SEL | LIC101_I_AUTO_SEL |
| G08 | Manual/automatic integral selection | SEL | LIC101_I_MODE_SEL |
| G09 | Manual command tracking | Conditional MOVE | LV101_MANUAL |
| E05 | Modified dynamic integral limiting | LIMIT | LIC101_I_LIMITED |
| E06 | Modified integral storage and protective reset | SEL | LIC101_I_TERM |

All nine additional ladder rungs and both modified
integral controller rungs were visually verified
using OpenPLC debugger screenshots.

---

## 40.4 Controller Logic

### Manual Demand Limiting

```iecst
LIC101_MAN_LIMITED := LIMIT(
    0.0,
    LV101_MANUAL,
    100.0
);
```

### Combined Bias, P and D Calculation

```iecst
LIC101_PD_BASE := LIC101_P_RAW + LIC101_D_TERM;
```

### Dynamic Integral Limits

```iecst
LIC101_I_MIN := 0.0 - LIC101_PD_BASE;

LIC101_I_MAX := 100.0 - LIC101_PD_BASE;
```

### Manual Mode Integral Tracking

```iecst
LIC101_I_MAN_TRACK := LIC101_MAN_LIMITED
                      - LIC101_PD_BASE;
```

### Automatic Transfer Initialization

```iecst
LIC101_I_AUTO_TRACK := LV101_OUTPUT
                       - LIC101_PD_BASE;
```

### Modified Integral Limiting

```iecst
LIC101_I_LIMITED := LIMIT(
    LIC101_I_MIN,
    LIC101_I_CANDIDATE,
    LIC101_I_MAX
);
```

### Automatic Integral Selection

```iecst
LIC101_I_AUTO_SEL := SEL(
    LIC101_D_READY,
    LIC101_I_AUTO_TRACK,
    LIC101_I_LIMITED
);
```

### Manual/Automatic Integral Selection

```iecst
LIC101_I_MODE_SEL := SEL(
    AUTO_MODE,
    LIC101_I_MAN_TRACK,
    LIC101_I_AUTO_SEL
);
```

### Integral Storage and Protective Reset

```iecst
LIC101_I_TERM := SEL(
    LV101_PERMISSIVE,
    0.0,
    LIC101_I_MODE_SEL
);
```

### Manual Command Tracking

```iecst
IF AUTO_MODE THEN
    LV101_MANUAL := LV101_OUTPUT;
END_IF;
```

---

# 41. PHASE 6D FUNCTIONAL TESTS

## 41.1 Dynamic Integral Limit Tests

### Controller Configuration

- Setpoint = 60%
- Proportional gain = 2.0
- Integral gain = 0.1
- Derivative gain = 0.5
- Controller bias = 50%
- Derivative contribution settled near zero

| Test ID | Raw Input | PV | PD Base | I_MIN | I_MAX | Status |
|---|---:|---:|---:|---:|---:|---|
| TC-643 | 13824 | 50% | 70 | -70 | 30 | Observed |
| TC-644 | 20736 | 75% | 20 | -20 | 80 | Not Run |
| TC-645 | 6912 | 25% | 120 | -120 | -20 | Not Run |

Dynamic integral limits constrain the combined
controller demand instead of applying fixed,
independent integral limits.

---

## 41.2 Upper Saturation Anti-Windup Test

### Test ID: TC-646

### Test Conditions

- Process variable = 50%
- Setpoint = 60%
- Manual demand initially = 40%
- Normal operating permissives satisfied
- Automatic mode enabled following manual tracking

### Expected Results

| Variable | Expected Saturated Value |
|---|---:|
| LIC101_PD_BASE | 70.0 |
| LIC101_I_MAX | 30.0 |
| LIC101_I_TERM | 30.0 |
| LIC101_PID_RAW | Approximately 100.0 |
| PID_OUTPUT | 100.0 |

### Acceptance Criteria

The integral contribution must not exceed its
dynamically calculated upper limit.

**Status: Not Run**

---

## 41.3 Lower Saturation Anti-Windup Test

### Test ID: TC-647

### Test Conditions

- Process variable = 75%
- Setpoint = 60%
- Manual demand initially = 40%
- Normal operating permissives satisfied
- Automatic mode enabled following manual tracking

### Expected Results

| Variable | Expected Saturated Value |
|---|---:|
| LIC101_PD_BASE | 20.0 |
| LIC101_I_MIN | -20.0 |
| LIC101_I_TERM | -20.0 |
| LIC101_PID_RAW | Approximately 0.0 |
| PID_OUTPUT | 0.0 |

### Acceptance Criteria

The integral contribution must not fall below its
dynamically calculated lower limit.

**Status: Not Run**

---

## 41.4 Recovery From Saturation Tests

| Test ID | Description | Test Action | Expected Result | Status |
|---|---|---|---|---|
| TC-648 | Upper saturation recovery | Increase PV from 50% to 75% following upper saturation | Controller responds downward without excessive accumulated positive integral | Not Run |
| TC-649 | Lower saturation recovery | Decrease PV from 75% to 50% following lower saturation | Controller responds upward without excessive accumulated negative integral | Not Run |

Exact transient controller behavior depends on the
measurement step, derivative response and PLC scan timing.

---

## 41.5 Manual Mode Integral Tracking Tests

### Test Configuration

- AUTO_MODE = FALSE
- Process variable = 50%
- Setpoint = 60%
- Combined bias, P and D contribution = 70%
- Normal valve operating permissives satisfied

| Test ID | Manual Demand | Expected Integral | Expected PID Output | Expected LV101_OUTPUT | Status |
|---|---:|---:|---:|---:|---|
| TC-650 | 40% | -30% | 40% | 40% | Not Run |
| TC-651 | 80% | 10% | 80% | 80% | Not Run |

The calculated PID demand must track the manual
valve command during manual operation.

---

## 41.6 Manual-to-Automatic Bumpless Transfer Test

### Test ID: TC-652

### Test Procedure

1. Establish manual operation.
2. Set the manual valve demand to 40%.
3. Confirm that the PID demand tracks the manual demand.
4. Switch AUTO_MODE to TRUE.
5. Observe the valve command during the transition.

### Expected Results

| Operating Stage | Expected Valve Command |
|---|---|
| Manual operation | 40% |
| First automatic scan | Approximately 40% |
| Subsequent automatic scans | Normal PID correction |

### Acceptance Criteria

No unintended step change occurs during the first
automatic scan, assuming unchanged process inputs
and normal operating permissives.

**Status: Not Run**

---

## 41.7 Automatic-to-Manual Bumpless Transfer Test

### Test ID: TC-653

### Test Procedure

1. Establish normal automatic operation.
2. Observe LV101_OUTPUT.
3. Confirm LV101_MANUAL tracks the valve command.
4. Switch to manual mode without changing the demand.
5. Verify that the valve continues at the tracked command.
6. Verify that manual demand adjustment becomes available.

**Expected Result: No unintended valve command step**

**Status: Not Run**

---

## 41.8 Protective Override Integration Test

### Test ID: TC-654

Activate the simulated high-high level switch during
automatic operation.

| Variable | Expected Value |
|---|---|
| INLET_TRIP | TRUE |
| XV101_CMD | FALSE |
| LV101_PERMISSIVE | FALSE |
| LIC101_I_TERM | 0.0 |
| LIC101_D_TERM | 0.0 |
| LV101_OUTPUT | 0.0 |
| LV101_RAW_OUT | 0 |

Protective overrides must take priority over integral
tracking and automatic controller operation.

**Status: Not Run**

---

## 41.9 Controlled Restart Test

### Test ID: TC-655

### Test Procedure

1. Clear the high-high level condition.
2. Confirm the existing trip remains latched.
3. Perform a valid trip reset.
4. Issue a new system enable rising edge.
5. Confirm that all operating permissives are restored.
6. Observe automatic controller initialization.

### Expected Result

The first enabled automatic scan initializes the
controller using the previously closed valve command.

Normal PID correction resumes following initialization.

**Status: Not Run**

---

## 41.10 Regression Test

### Test ID: TC-656

Verify the following existing functions:

- Manual valve control
- Automatic valve control
- Controller output limiting
- Measurement quality override
- Integral retention at zero process error
- Derivative reset during disabled operation
- Trip latching and controlled restart

Manual-mode integral tracking intentionally replaces
the preliminary manual-mode integral reset behavior
introduced in Phase 6B.

Integral retention at zero error is expected under
stable, unsaturated automatic operating conditions.

**Status: Not Run**

---

# 42. DEBUGGER VERIFICATION RECORD

| Variable | Expected | Observed | Result |
|---|---:|---:|---|
| LIC101_MAN_LIMITED | 0.0 | 0.0 | Match |
| LIC101_PD_BASE | 70.0 | 70.0 | Match |
| LIC101_I_MIN | -70.0 | -70.0 | Match |
| LIC101_I_MAX | 30.0 | 30.0 | Match |
| LIC101_I_MAN_TRACK | -70.0 | -70.0 | Match |
| LIC101_I_AUTO_TRACK | -70.0 | -70.0 | Match |
| LIC101_I_LIMITED | 0.1 | 0.1 | Match |
| LIC101_I_AUTO_SEL | -70.0 | -70.0 | Match |
| LIC101_I_MODE_SEL | -70.0 | -70.0 | Match |
| LIC101_I_TERM | 0.0 with permissive unavailable | 0.0 | Match |

The observed values demonstrate correct implementation
of the dynamic integral limits, tracking calculations
and integral selection logic.

---

# 43. PHASE 6D TEST EXECUTION RECORD

| Test ID | Description | Actual Result / Evidence | Status |
|---|---|---|---|
| TC-643 | Normal dynamic integral limits | -70 and 30 observed | Observed |
| TC-644 | Dynamic limits at 75% PV | Pending | Not Run |
| TC-645 | Dynamic limits at 25% PV | Pending | Not Run |
| TC-646 | Upper saturation anti-windup | Pending | Not Run |
| TC-647 | Lower saturation anti-windup | Pending | Not Run |
| TC-648 | Upper saturation recovery | Pending | Not Run |
| TC-649 | Lower saturation recovery | Pending | Not Run |
| TC-650 | Manual tracking at 40% | Pending | Not Run |
| TC-651 | Manual tracking at 80% | Pending | Not Run |
| TC-652 | Manual-to-automatic transfer | Pending | Not Run |
| TC-653 | Automatic-to-manual transfer | Pending | Not Run |
| TC-654 | Protective override integration | Pending | Not Run |
| TC-655 | Controlled controller restart | Pending | Not Run |
| TC-656 | Controller regression testing | Pending | Not Run |

---

# 44. CONSOLIDATED TEST COVERAGE

| Phase | Test Range | Planned Tests |
|---|---|---:|
| 6A — Proportional Control | TC-601 to TC-617 | 17 |
| 6B — Integral Control | TC-618 to TC-630 | 13 |
| 6C — Derivative Control | TC-631 to TC-642 | 12 |
| 6D — Anti-Windup and Bumpless Transfer | TC-643 to TC-656 | 14 |
| **Total** | **TC-601 to TC-656** | **56** |

## Phase 6D Results Summary

| Metric | Result |
|---|---:|
| Planned Tests | 14 |
| Confirmed Passed | 0 |
| Observed | 1 |
| Failed | 0 |
| Not Run | 13 |

Update the execution statuses following confirmation
of all functional test results.

---

# 45. PHASE 6D ACCEPTANCE CHECKLIST

- [x] Dynamic integral limits implemented.
- [x] Manual demand limiting implemented.
- [x] Manual integral tracking implemented.
- [x] Automatic transfer initialization implemented.
- [x] Automatic and manual integral selection implemented.
- [x] Protective integral reset implemented.
- [x] Manual command tracking implemented.
- [x] Ladder configurations visually verified.
- [ ] Complete ladder execution sequence confirmed.
- [ ] Upper saturation anti-windup verified.
- [ ] Lower saturation anti-windup verified.
- [ ] Saturation recovery verified.
- [ ] Manual-mode tracking verified.
- [ ] Manual-to-automatic transfer verified.
- [ ] Automatic-to-manual transfer verified.
- [ ] Protective overrides verified.
- [ ] Controlled restart verified.
- [ ] Regression tests verified.
- [ ] All simulation forces removed.
- [ ] Phase 6D changes committed to Git.

**Phase 6D Status: Implementation Verified — Functional Acceptance Pending**

---

# 46. CONCLUSION

Phase 6D introduces dynamic integral limiting and
operating-mode tracking to the LIC-101 PID controller.

These improvements are intended to reduce integral
windup during saturation and prevent unnecessary
valve command disturbances during mode transitions.

The implementation has been visually verified.

Final functional acceptance remains subject to
confirmation of TC-643 through TC-656.

---

# 47. DOCUMENT REVISION HISTORY

| Version | Description | Author |
|---|---|---|
| 1.0 | Phase 6A proportional controller | Damian Aluku |
| 1.1 | Phase 6B integral controller | Damian Aluku |
| 1.2 | Phase 6C derivative controller | Damian Aluku |
| 1.3 | Phase 6D anti-windup and bumpless transfer | Damian Aluku |

---

# 48. NEXT DEVELOPMENT PHASE

## Phase 6E.1 — Dynamic Tank Process Simulation

### Objective

Validate the dynamic tank process model, simulated
transmitter feedback, inlet and outlet flow calculations,
volume accumulation, and closed-loop integration.

### Simulation Configuration

| Parameter | Value |
|---|---:|
| Tank capacity | 10000 L |
| Initial tank volume | 5000 L |
| Initial tank level | 50% |
| Maximum inlet flow | 100 L/s |
| Requested outlet flow | 50 L/s |
| Simulation time step | 0.1 s |
| Minimum transmitter raw value | 0 |
| Maximum transmitter raw value | 27648 |

### Test Results

| Test ID | Description | Expected Result | Status |
|---|---|---|---|
| TC-657 | Physical transmitter source selection | Physical raw input selected when simulation is disabled | Pending |
| TC-658 | Simulated transmitter source selection | Simulated raw input selected when simulation is enabled | Pending |
| TC-659 | Simulation disabled | Tank volume remains constant despite nonzero net flow | Pending |
| TC-660 | Balanced inlet and outlet flow | Tank volume remains constant at equal flows | Pending |
| TC-661 | Positive net flow | Tank volume increases | Pending |
| TC-662 | Negative net flow | Tank volume decreases | Pending |
| TC-663 | Inlet isolation valve closed | Simulated inlet flow becomes zero | Baseline observed |
| TC-664 | Outlet pump stopped | Simulated outlet flow becomes zero | Baseline observed |
| TC-665 | Outlet flow limiting | Outlet flow request restricted to 0–100 L/s | Pending |
| TC-666 | Simulation reset | Tank volume returns to 5000 L | Pending |
| TC-667 | Tank volume limiting | Tank volume remains within 0–10000 L | Pending |
| TC-668 | Closed-loop PID integration | Controller responds to simulated level feedback | Pending |

### Observed Baseline

- Tank volume: 5000 L
- Normalized tank level: 0.5
- Simulated transmitter raw value: 13824
- Inlet flow: 0 L/s
- Outlet flow: 0 L/s
- Net flow: 0 L/s
- Tank volume change: 0 L

### Conclusion

The dynamic tank simulation has been implemented
through rungs H01–H14.

Baseline calculations have been verified through
OpenPLC debugging. Dynamic functional tests must
be completed before final acceptance.