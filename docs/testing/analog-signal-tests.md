# Analog Signal Processing — Test Plan and Results

| Document field   | Value                                 |
| ---------------- | ------------------------------------- |
| Project          | TankControlSystem                     |
| Author           | Damian Aluku                          |
| Platform         | OpenPLC                               |
| Phase            | 5A — Analog Signal Processing         |
| Branch           | `feat/analog-signal-processing`       |
| Repository path  | `docs/testing/analog-signal-tests.md` |
| Revision         | 1.0                                   |
| Execution status | Not run                               |

## 1. Objective

Verify that the simulated LT-101 level transmitter signal is converted from a signed integer raw input into engineering units, validated against the configured current limits, and correctly integrated with the existing inlet trip logic.

This test plan covers ladder rungs A01–A13 and the Phase 4B inlet trip interface. Phase 5B analog alarm hysteresis and Phase 5C valve control are excluded and will be documented separately as the project progresses.

## 2. Test configuration

| Parameter                 | Value                  |
| ------------------------- | ---------------------- |
| Raw input tag             | `LT101_RAW` (INT)      |
| Nominal raw range         | 0–27648 counts         |
| Nominal transmitter range | 4–20 mA                |
| Nominal level range       | 0–100%                 |
| Tank height               | 2.0 m                  |
| `TANK_CAPACITY`           | 10000.0 L              |
| Acceptable current range  | 3.8–20.5 mA, inclusive |
| Underrange threshold      | Below 4.0 mA           |
| Overrange threshold       | Above 20.0 mA          |

The raw-count convention is specific to this simulation. Negative raw values and values above 27648 are deliberately injected to exercise off-range readings. Real analog modules may use a different representation or separate diagnostic flags. These limits are project assumptions, not a universal industrial safety specification.

## 3. Logic under test

| Rung | Operation          | Expected expression                             |
| ---- | ------------------ | ----------------------------------------------- |
| A01  | INT_TO_REAL        | `LT101_RAW_REAL := INT_TO_REAL(LT101_RAW)`      |
| A02  | DIV                | `LT101_NORM := LT101_RAW_REAL / 27648.0`        |
| A03  | MUL                | `LT101_PV := LT101_NORM * 100.0`                |
| A04  | MUL                | `LT101_MA_SPAN := LT101_NORM * 16.0`            |
| A05  | ADD                | `LT101_MA := LT101_MA_SPAN + 4.0`               |
| A06  | MUL                | `LT101_HEIGHT := LT101_NORM * 2.0`              |
| A07  | MUL                | `LT101_VOLUME := LT101_NORM * TANK_CAPACITY`    |
| A08  | GE                 | `LT101_LOW_OK := LT101_MA >= 3.8`               |
| A09  | LE                 | `LT101_HIGH_OK := LT101_MA <= 20.5`             |
| A10  | Series NO contacts | `LT101_VALID := LT101_LOW_OK AND LT101_HIGH_OK` |
| A11  | NC contact         | `LT101_FAULT := NOT LT101_VALID`                |
| A12  | LT                 | `LT101_UNDERRANGE := LT101_MA < 4.0`            |
| A13  | GT                 | `LT101_OVERRANGE := LT101_MA > 20.0`            |

Phase 5A values are not clamped: negative and above-100% readings are expected for out-of-range raw values. Limiting for control use belongs to a later phase. Volume assumes a constant cross-sectional tank area.

## 4. Preconditions and procedure

Use a simulation or offline test environment only. Do not force I/O on operating equipment.

1. Save the project and build the PLC program. Resolve all compilation errors before testing.
2. Confirm A01–A13 execute in order, before the discrete trip logic.
3. Start the OpenPLC simulator or isolated runtime and connect the debugger.
4. Monitor `LT101_RAW`, `LT101_RAW_REAL`, `LT101_NORM`, `LT101_MA_SPAN`, `LT101_MA`, `LT101_PV`, `LT101_HEIGHT`, `LT101_VOLUME`, and all six validation flags.
5. Inject each raw integer from Section 5 into `LT101_RAW`. Do not force calculated values or validation flags.
6. Allow enough PLC scans for all outputs to settle. Compare the observed values against both expected-result tables and record the actual readings and status.
7. Carry out the trip sequence in Section 7 with other trip causes inactive.
8. Remove all test forces after completing the tests and restore the normal simulation state.

If the simulator cannot inject a signed out-of-range raw input, mark that case **Blocked** and record the reason; do not mark it as passed.

### Acceptance criteria

- `LT101_RAW_REAL` equals the injected integer represented as REAL.
- `LT101_NORM` and `LT101_MA_SPAN` agree with A02 and A04.
- All Boolean values must match exactly.
- Comparing against the rounded values in Section 5, allow ±0.00001 mA, ±0.001 percentage points, ±0.0001 m and ±0.05 L. For a debugger with fewer displayed digits, record the display precision and use sufficient precision to distinguish boundary cases.
- Boundary cases must be assessed using raw counts and the Boolean flags, not by rounding the displayed current before comparison.
- A passed test requires observed evidence; expected results alone are not proof of execution.

## 5. Expected scaling results (TC-501–TC-513)

| Test ID | Scenario                       | Raw count | Current (mA) | Level (%) | Height (m) | Volume (L) |
| ------- | ------------------------------ | --------: | -----------: | --------: | ---------: | ---------: |
| TC-501  | Zero-scale                     |         0 |      4.00000 |    0.0000 |    0.00000 |      0.000 |
| TC-502  | 25% level                      |      6912 |      8.00000 |   25.0000 |    0.50000 |   2500.000 |
| TC-503  | 50% level                      |     13824 |     12.00000 |   50.0000 |    1.00000 |   5000.000 |
| TC-504  | 75% level                      |     20736 |     16.00000 |   75.0000 |    1.50000 |   7500.000 |
| TC-505  | Full-scale                     |     27648 |     20.00000 |  100.0000 |    2.00000 |  10000.000 |
| TC-506  | Just below 4 mA                |        -1 |      3.99942 |   -0.0036 |   -0.00007 |     -0.362 |
| TC-507  | Just inside lower valid limit  |      -345 |      3.80035 |   -1.2478 |   -0.02496 |   -124.783 |
| TC-508  | Just outside lower valid limit |      -346 |      3.79977 |   -1.2514 |   -0.02503 |   -125.145 |
| TC-509  | Just above 20 mA               |     27649 |     20.00058 |  100.0036 |    2.00007 |  10000.362 |
| TC-510  | At upper valid limit           |     28512 |     20.50000 |  103.1250 |    2.06250 |  10312.500 |
| TC-511  | Just outside upper valid limit |     28513 |     20.50058 |  103.1286 |    2.06257 |  10312.862 |
| TC-512  | Zero-current simulation        |     -6912 |      0.00000 |  -25.0000 |   -0.50000 |  -2500.000 |
| TC-513  | Maximum signed INT             |     32767 |     22.96238 |  118.5149 |    2.37030 |  11851.490 |

## 6. Expected transmitter validation results

Each row refers to the same test ID and raw input as Section 5.

| Test ID | LOW_OK | HIGH_OK | VALID | FAULT | UNDERRANGE | OVERRANGE |
| ------- | ------ | ------- | ----- | ----- | ---------- | --------- |
| TC-501  | TRUE   | TRUE    | TRUE  | FALSE | FALSE      | FALSE     |
| TC-502  | TRUE   | TRUE    | TRUE  | FALSE | FALSE      | FALSE     |
| TC-503  | TRUE   | TRUE    | TRUE  | FALSE | FALSE      | FALSE     |
| TC-504  | TRUE   | TRUE    | TRUE  | FALSE | FALSE      | FALSE     |
| TC-505  | TRUE   | TRUE    | TRUE  | FALSE | FALSE      | FALSE     |
| TC-506  | TRUE   | TRUE    | TRUE  | FALSE | TRUE       | FALSE     |
| TC-507  | TRUE   | TRUE    | TRUE  | FALSE | TRUE       | FALSE     |
| TC-508  | FALSE  | TRUE    | FALSE | TRUE  | TRUE       | FALSE     |
| TC-509  | TRUE   | TRUE    | TRUE  | FALSE | FALSE      | TRUE      |
| TC-510  | TRUE   | TRUE    | TRUE  | FALSE | FALSE      | TRUE      |
| TC-511  | TRUE   | FALSE   | FALSE | TRUE  | FALSE      | TRUE      |
| TC-512  | FALSE  | TRUE    | FALSE | TRUE  | TRUE       | FALSE     |
| TC-513  | TRUE   | FALSE   | FALSE | TRUE  | FALSE      | TRUE      |

### Boundary interpretation

- Raw -345 produces approximately 3.80035 mA and remains valid; raw -346 produces approximately 3.79977 mA and is invalid. Exactly 3.8 mA cannot be represented by an integer raw count under this mapping.
- Raw 28512 represents exactly 20.5 mA and remains valid; raw 28513 exceeds the limit.
- At 4.0 mA and 20.0 mA, both underrange and overrange flags are FALSE.
- A signal can be outside the nominal 4–20 mA span and still be valid, provided it remains inside the 3.8–20.5 mA validation window.

## 7. Inlet trip integration (TC-514–TC-516)

Existing Phase 4B logic:

```iecst
INLET_TRIP_CAUSE := LSHH101 OR AIR_FAULT OR NOT LT101_VALID;
INLET_TRIP := INLET_TRIP_CAUSE OR (INLET_TRIP AND NOT TRIP_RESET_PULSE);
```

For this sequence, keep other trip causes inactive (`LSHH101 = FALSE`, `AIR_FAULT = FALSE`). Start with a valid transmitter input and normal operating permissives. Clear any previous trip with a reset pulse, release reset, and enable the system normally before TC-514. Verify `XV101_CMD = TRUE` at baseline. Do not bypass permissives.

| Test ID | Action                                                                                                                                                                          | Expected result                                                                                                                                                        |
| ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| TC-514  | Set raw to -346. While fault remains active, press and release TRIP_RESET.                                                                                                      | LT101_VALID = FALSE; LT101_FAULT = TRUE; INLET_TRIP_CAUSE = TRUE; INLET_TRIP = TRUE; XV101_CMD = FALSE. Reset must not clear an active trip.                           |
| TC-515  | Restore raw to 13824 without issuing a reset pulse.                                                                                                                             | LT101_VALID = TRUE; LT101_FAULT = FALSE; INLET_TRIP_CAUSE = FALSE; INLET_TRIP remains TRUE; XV101_CMD remains FALSE.                                                   |
| TC-516  | With valid raw and all other trip causes cleared, issue a fresh rising edge of TRIP_RESET, then release reset. Check valve command before and after normal SYSTEM_ENABLE pulse. | INLET_TRIP clears; XV101_CMD stays FALSE until a new enable pulse and all required inlet permissives are satisfied. No automatic opening upon fault recovery or reset. |

Repeat the TC-514 fault injection with raw 28513 if practical to verify the upper fault path too.

## 8. Test execution record

**Tester:** ********\_\_\_\_********  
**Execution date:** ********\_\_\_\_********  
**OpenPLC editor/runtime version:** ********\_\_\_\_********  
**Commit or build reference:** ********\_\_\_\_********  
**Test environment:** ********\_\_\_\_********

Status values: Not Run / Pass / Fail / Blocked. Enter measured results (or an evidence reference with readings) rather than copying the expected results.

| Test ID | Actual readings / observed behavior | Status  | Evidence / issue reference |
| ------- | ----------------------------------- | ------- | -------------------------- |
| TC-501  | —                                   | Not Run | —                          |
| TC-502  | —                                   | Not Run | —                          |
| TC-503  | —                                   | Not Run | —                          |
| TC-504  | —                                   | Not Run | —                          |
| TC-505  | —                                   | Not Run | —                          |
| TC-506  | —                                   | Not Run | —                          |
| TC-507  | —                                   | Not Run | —                          |
| TC-508  | —                                   | Not Run | —                          |
| TC-509  | —                                   | Not Run | —                          |
| TC-510  | —                                   | Not Run | —                          |
| TC-511  | —                                   | Not Run | —                          |
| TC-512  | —                                   | Not Run | —                          |
| TC-513  | —                                   | Not Run | —                          |
| TC-514  | —                                   | Not Run | —                          |
| TC-515  | —                                   | Not Run | —                          |
| TC-516  | —                                   | Not Run | —                          |

## 9. Test summary

| Metric              | Count |
| ------------------- | ----: |
| Total planned tests |    16 |
| Passed              |     0 |
| Failed              |     0 |
| Blocked             |     0 |
| Not run             |    16 |

**Overall result: Not Run — pending execution and review.**

## 10. Defects and corrective actions

| Issue ID | Related test | Description | Corrective action | Retest result |
| -------- | ------------ | ----------- | ----------------- | ------------- |
| —        | —            | —           | —                 | —             |

Any unexpected result must be investigated, corrected and retested before Phase 5A is accepted.

## 11. Completion checklist

- [ ] Build completed without errors.
- [ ] A01–A07 scaling verified at 0%, 25%, 50%, 75% and 100%.
- [ ] A08–A13 nominal and off-range signal validation verified.
- [ ] Inlet trip, latch, reset and restart behavior verified.
- [ ] Actual results and evidence recorded.
- [ ] All failed and blocked tests resolved or explicitly reviewed.
- [ ] Simulation forces removed.
- [ ] Phase 5A accepted.

**Acceptance date:** ********\_\_\_\_********  
**Reviewer:** ********\_\_\_\_********

## 12. Next phase

Extend this document for Phase 5B — Analog Level Alarms and Hysteresis, using TC-517 onward.

Suggested commit message:

```text
docs(testing): add Phase 5A analog signal test plan
```
