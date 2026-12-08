PROGRAM main

VAR
    (* Group A - Process Measurements *)
    LT101_RAW : INT := 13824; (* Simulated raw level signal *)
    LT101_MA : REAL := 12.0;
    LT101_PV : REAL := 50.0;
    LT101_VALID : BOOL := FALSE;
    FT101_PV : REAL := 0.0; (* Outlet flow in L/min *)
    LSHH101 : BOOL := FALSE;
    LSLL101 : BOOL := FALSE; (* Low-low level condition *)
    AIR_SUPPLY_OK : BOOL := TRUE;

    (* Group B - Operator Commands *)
    SYSTEM_ENABLE : BOOL := FALSE; (* System operating enable *)
    AUTO_MODE : BOOL := TRUE;
    LIC101_SP : REAL := 60.0;
    LV101_MANUAL : REAL := 0.0; (* Manual valve opening request *)
    P101_START : BOOL := FALSE;
    P101_STOP : BOOL := FALSE; (* Pump stop request *)
    TRIP_RESET : BOOL := FALSE;
    ALARM_ACK : BOOL := FALSE;

    (* Group C - Final Control Elements *)
    LV101_OUTPUT : REAL := 0.0;
    XV101_CMD : BOOL := FALSE; (* Isolation valve open command *)
    P101_RUN_CMD : BOOL := FALSE;

    (* Group D - Equipment Feedback *)
    ZSO101 : BOOL := FALSE; (* Isolation valve open feedback *)
    ZSC101 : BOOL := TRUE;
    P101_FB : BOOL := FALSE;
    P101_OL : BOOL := FALSE;

    (* Group E - Alarms and Interlocks *)
    LAH101 : BOOL := FALSE;
    LAL101 : BOOL := FALSE;
    LAHH101 : BOOL := FALSE;
    LALL101 : BOOL := FALSE;
    LT101_FAULT : BOOL := FALSE;
    P101_PERMISSIVE : BOOL := FALSE;
    P101_TRIP : BOOL := FALSE; (* Latched pump trip *)
    INLET_TRIP : BOOL := FALSE;
    AIR_FAULT : BOOL := FALSE; (* Instrument air failure alarm *)

    (* Group F - Design Parameters *)
    LEVEL_HH_SP : REAL := 90.0;
    LEVEL_H_SP : REAL := 80.0;
    LEVEL_L_SP : REAL := 30.0;
    LEVEL_LL_SP : REAL := 20.0;
    TANK_CAPACITY : REAL := 10000.0;
    QIN_MAX : REAL := 120.0;
    QOUT_NOMINAL : REAL := 60.0;
    RAW_MIN : INT := 0;
    RAW_MAX : INT := 27648;
END_VAR


{
  "name": "main",
  "rungs": []
}
END_PROGRAM