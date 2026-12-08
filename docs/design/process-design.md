# Process Design Specification

Document ID: PDS-001
Revision: 00

## 1. Process Description

The system consists of a water storage tank supplied through
an on/off isolation valve and a modulating inlet control valve.
A centrifugal pump transfers water from the tank to downstream
users.

## 2. Design Parameters

| Parameter             | Value                   |
| --------------------- | ----------------------- |
| Tank capacity         | 10,000 L                |
| Tank height           | 2 m                     |
| Cross-sectional area  | 5 m²                    |
| Initial tank level    | 50%                     |
| Normal level setpoint | 60%                     |
| Maximum inlet flow    | 120 L/min               |
| Nominal outlet flow   | 60 L/min                |
| High-high level       | 90%                     |
| High level alarm      | 80%                     |
| Low level alarm       | 30%                     |
| Low-low level         | 20%                     |
| PLC task interval     | 100 ms (initial target) |

## 3. Governing Equations

Tank volume:
V = A \* h

Volume balance:
dV/dt = Qin - Qout

Liquid height balance:
dh/dt = (Qin - Qout) / A

Inlet flow:
Qin = 120 \* (ValveOpening / 100)

All quantities must be converted to consistent units
before numerical integration.

## 4. Steady-State Operating Condition

Inlet valve opening: 50%
Inlet flow: 60 L/min
Outlet flow: 60 L/min
Net flow: 0 L/min

At steady state, the liquid level remains constant.

## 5. Design Assumptions

- Water is incompressible.
- Water density is constant.
- Tank cross-sectional area is constant.
- Inlet flow varies linearly with valve opening.
- Outlet pump delivers constant nominal flow when running.
- Pipeline pressure losses are initially neglected.
- The tank is atmospheric.

## 6. Limitations

This is a conceptual educational process simulation.
Actual valve sizing, pump selection, hydraulic analysis
and safety validation are outside the initial project scope.
