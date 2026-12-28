# PID Controller Implementation — Test Plan and Results

## 1. Document Information

| Parameter | Description |
|---|---|
| Project | TankControlSystem |
| Project Title | Instrumentation and Process Control System |
| Author | Damian Aluku |
| Platform | OpenPLC Editor |
| Programming Language | Ladder Diagram (LD) |
| Controller | LIC-101 |
| Development Branch | feat/pid-control |
| Document Version | 1.0 |
| Test Environment | OpenPLC Simulation |
| Development Phase | 6A — Proportional Control |
| Test Status | Passed — developer reported |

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

| Phase | Description | Status |
|---|---|---|
| 6A | Proportional controller implementation | Completed |
| 6B | Integral control and PI controller | Pending |
| 6C | Derivative control and complete PID controller | Pending |
| 6D | Anti-windup and bumpless transfer | Pending |
| 6E | Dynamic tank process simulation | Pending |
| 6F | Controller tuning and performance testing | Pending |
| 6G | Final documentation and verification | Pending |

---

## 4. Controller Configuration

| Parameter | Value |
|---|---|
| Controller Tag | LIC-101 |
| Controller Type | Proportional |
| Measurement Instrument | LT-101 |
| Final Control Element | LV-101 |
| Controller Action | Reverse Acting |
| Normal Setpoint | 60% |
| Proportional Gain (Kp) | 2.0 |
| Controller Bias | 50% |
| Minimum Setpoint | 0% |
| Maximum Setpoint | 100% |
| Minimum Output | 0% |
| Maximum Output | 100% |
| Configured PLC Task Interval | 100 ms |

The initial controller gain and bias are selected for
simulation and educational purposes. Final controller
parameters will be determined during dynamic process
simulation and tuning.

---

## 5. Controller Variables

| Variable | Data Type | Description |
|---|---|---|
| LIC101_SP | REAL | Desired tank level |
| LIC101_SP_LIMITED | REAL | Limited controller setpoint |
| LT101_PV_LIMITED | REAL | Limited measured tank level |
| LIC101_KP | REAL | Proportional controller gain |
| LIC101_BIAS | REAL | Controller output bias |
| LIC101_ERROR | REAL | Difference between SP and PV |
| LIC101_P_TERM | REAL | Proportional controller contribution |
| LIC101_P_RAW | REAL | Unrestricted proportional controller output |
| PID_OUTPUT | REAL | Limited controller output |
| AUTO_MODE | BOOL | Manual or automatic mode selection |
| LV101_OUTPUT | REAL | Final valve opening command |
| LV101_PERMISSIVE | BOOL | Valve operating permissive |

---

## 6. Ladder Logic Reference

| Rung | Function | Block | Output |
|---|---|---|---|
| D01 | Setpoint limiting | LIMIT | LIC101_SP_LIMITED |
| D02 | Process error calculation | SUB | LIC101_ERROR |
| D03 | Proportional term calculation | MUL | LIC101_P_TERM |
| D04 | Controller bias addition | ADD | LIC101_P_RAW |
| D05 | Controller output limiting | LIMIT | PID_OUTPUT |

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

| Parameter | Value |
|---|---:|
| LIC101_SP | 60.0 |
| LT101_RAW | 13824 |
| LT101_PV_LIMITED | 50.0 |
| LIC101_KP | 2.0 |
| LIC101_BIAS | 50.0 |

### Expected and Observed Results

| Variable | Expected | Observed | Status |
|---|---:|---:|---|
| LIC101_SP_LIMITED | 60.0 | 60.0 | Pass |
| LIC101_ERROR | 10.0 | 10.0 | Pass |
| LIC101_P_TERM | 20.0 | 20.0 | Pass |
| LIC101_P_RAW | 70.0 | 70.0 | Pass |
| PID_OUTPUT | 70.0 | 70.0 | Pass |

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
|---|---:|---:|---:|---:|---:|---|
| TC-601 | 0 | 0% | 60 | 120 | 100% | Pass |
| TC-602 | 6912 | 25% | 35 | 70 | 100% | Pass |
| TC-603 | 13824 | 50% | 10 | 20 | 70% | Pass |
| TC-604 | 16589 | 60% | Approx. 0 | Approx. 0 | Approx. 50% | Pass |
| TC-605 | 20736 | 75% | -15 | -30 | 20% | Pass |
| TC-606 | 27648 | 100% | -40 | -80 | 0% | Pass |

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
|---|---:|---:|---:|---|
| TC-607 | 0.0 | 0 | 50% | Pass |
| TC-608 | 1.0 | 10 | 60% | Pass |
| TC-609 | 2.0 | 20 | 70% | Pass |
| TC-610 | 3.0 | 30 | 80% | Pass |
| TC-611 | 5.0 | 50 | 100% | Pass |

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
|---|---:|---:|---|
| TC-612 | -10.0 | 0.0 | Pass |
| TC-613 | 120.0 | 100.0 | Pass |
| TC-614 | 60.0 | 60.0 | Pass |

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

| Test ID | Test Condition | Expected PID_OUTPUT | Expected LV101_OUTPUT | Status |
|---|---|---:|---:|---|
| TC-615 | Automatic mode with normal permissives | 70% | 70% | Pass |
| TC-616 | Manual mode with normal permissives | 70% | 40% | Pass |
| TC-617 | Automatic mode with high-high level switch activated | 70% | 0% | Pass |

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

| Test ID | Test Category | Status |
|---|---|---|
| TC-601 | Proportional response — zero level | Pass |
| TC-602 | Proportional response — quarter level | Pass |
| TC-603 | Proportional response — midpoint | Pass |
| TC-604 | Proportional response — near setpoint | Pass |
| TC-605 | Proportional response — above setpoint | Pass |
| TC-606 | Proportional response — full level | Pass |
| TC-607 | Zero proportional gain | Pass |
| TC-608 | Proportional gain = 1.0 | Pass |
| TC-609 | Proportional gain = 2.0 | Pass |
| TC-610 | Proportional gain = 3.0 | Pass |
| TC-611 | Proportional gain = 5.0 | Pass |
| TC-612 | Lower setpoint limit | Pass |
| TC-613 | Upper setpoint limit | Pass |
| TC-614 | Normal setpoint | Pass |
| TC-615 | Automatic valve control | Pass |
| TC-616 | Manual valve control | Pass |
| TC-617 | Protective override integration | Pass |

---

## 15. Test Summary

| Metric | Result |
|---|---:|
| Total Planned Tests | 17 |
| Total Executed Tests | 17 |
| Passed | 17 |
| Failed | 0 |
| Blocked | 0 |
| Not Run | 0 |
| Test Execution Progress | 100% |
| Pass Rate | 100% |

### Evidence Note

The successful completion of TC-601 through TC-617 was
confirmed by the project developer.

Baseline controller readings and ladder configurations
were additionally verified through debugger screenshots.

Individual measured-value logs for every functional test
have not been included in this revision.

---

## 16. Defects and Corrective Actions

| Defect ID | Description | Corrective Action | Status |
|---|---|---|---|
| None reported | No functional failures reported | Not applicable | Closed |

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

| Version | Description | Author |
|---|---|---|
| 1.0 | Phase 6A proportional controller implementation and test results | Damian Aluku |

---

## 20. Next Development Phase

Phase 6B — Integral Control and PI Controller Implementation.