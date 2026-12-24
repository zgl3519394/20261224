// PATH: _root/Device/Plc Logic/Application/PRG_MotorITF_Runtime
// === DECLARATION ===
PROGRAM PRG_MotorITF_Runtime
VAR
    xInitAttempted : BOOL;
    xInitialized : BOOL;
    diInitResult : DINT;
    diInitCallStatus : DINT;
    diCycleCallStatus : DINT;
    iDrive : INT;

END_VAR
VAR
    nTxNonzeroLanes : INT;
END_VAR

// === IMPLEMENTATION ===
GVL_FTS_PDO.FTSInput.TxPDO[1].comm_state := TO_UINT(FTS_MT_LINE_480mm.wState);
GVL_FTS_PDO.FTSInput.TxPDO[2].comm_state := TO_UINT(FTS_MT_LINE_480mm_1.wState);
GVL_FTS_PDO.FTSInput.TxPDO[3].comm_state := TO_UINT(FTS_MT_LINE_480mm_2.wState);
GVL_FTS_PDO.FTSInput.TxPDO[4].comm_state := TO_UINT(FTS_MT_LINE_480mm_3.wState);
GVL_FTS_PDO.FTSInput.TxPDO[5].comm_state := TO_UINT(FTS_MT_LINE_480mm_4.wState);
GVL_FTS_PDO.FTSInput.TxPDO[6].comm_state := TO_UINT(FTS_MT_LINE_480mm_5.wState);
GVL_FTS_PDO.FTSInput.TxPDO[7].comm_state := TO_UINT(FTS_MT_LINE_480mm_6.wState);
GVL_FTS_PDO.FTSInput.TxPDO[8].comm_state := TO_UINT(FTS_MT_LINE_480mm_7.wState);
GVL_FTS_PDO.FTSInput.TxPDO[9].comm_state := TO_UINT(FTS_MT_CURVE_368mm.wState);
GVL_FTS_PDO.FTSInput.TxPDO[10].comm_state := TO_UINT(FTS_MT_LINE_480mm_8.wState);
GVL_FTS_PDO.FTSInput.TxPDO[11].comm_state := TO_UINT(FTS_MT_CURVE_368mm_1.wState);
GVL_FTS_PDO.FTSInput.TxPDO[12].comm_state := TO_UINT(FTS_MT_LINE_480mm_9.wState);
GVL_FTS_PDO.FTSInput.TxPDO[13].comm_state := TO_UINT(FTS_MT_LINE_480mm_10.wState);
GVL_FTS_PDO.FTSInput.TxPDO[14].comm_state := TO_UINT(FTS_MT_LINE_480mm_11.wState);
GVL_FTS_PDO.FTSInput.TxPDO[15].comm_state := TO_UINT(FTS_MT_LINE_480mm_12.wState);
GVL_FTS_PDO.FTSInput.TxPDO[16].comm_state := TO_UINT(FTS_MT_LINE_480mm_13.wState);
GVL_FTS_PDO.FTSInput.TxPDO[17].comm_state := TO_UINT(FTS_MT_LINE_480mm_14.wState);
GVL_FTS_PDO.FTSInput.TxPDO[18].comm_state := TO_UINT(FTS_MT_LINE_480mm_15.wState);
GVL_FTS_PDO.FTSInput.TxPDO[19].comm_state := TO_UINT(FTS_MT_LINE_480mm_16.wState);
GVL_FTS_PDO.FTSInput.TxPDO[20].comm_state := TO_UINT(FTS_MT_CURVE_368mm_2.wState);
GVL_FTS_PDO.FTSInput.TxPDO[21].comm_state := TO_UINT(FTS_MT_LINE_480mm_17.wState);
GVL_FTS_PDO.FTSInput.TxPDO[22].comm_state := TO_UINT(FTS_MT_CURVE_368mm_3.wState);
// Explicit task reads for EtherCAT input channels, no shadow image.
nTxNonzeroLanes := 0;
FOR iDrive := 1 TO 22 DO
    IF (GVL_FTS_PDO.FTSInput.TxPDO[iDrive].SubPDO1 OR
        GVL_FTS_PDO.FTSInput.TxPDO[iDrive].SubPDO2 OR
        GVL_FTS_PDO.FTSInput.TxPDO[iDrive].SubPDO3 OR
        GVL_FTS_PDO.FTSInput.TxPDO[iDrive].SubPDO4 OR
        GVL_FTS_PDO.FTSInput.TxPDO[iDrive].SubPDO5 OR
        GVL_FTS_PDO.FTSInput.TxPDO[iDrive].SubPDO6 OR
        GVL_FTS_PDO.FTSInput.TxPDO[iDrive].SubPDO7 OR
        GVL_FTS_PDO.FTSInput.TxPDO[iDrive].SubPDO8 OR
        GVL_FTS_PDO.FTSInput.TxPDO[iDrive].SubPDO9 OR
        GVL_FTS_PDO.FTSInput.TxPDO[iDrive].SubPDO10) <> 0 THEN
        nTxNonzeroLanes := nTxNonzeroLanes + 1;
    END_IF;
END_FOR;


IF NOT GVL_MotorITF.xEnableCalls THEN
    GVL_MotorITF.xRuntimeReady := FALSE;
    xInitAttempted := FALSE;
ELSE
    IF NOT xInitialized AND NOT xInitAttempted THEN
        xInitAttempted := TRUE;
        diInitResult := -1;
        diInitCallStatus := TO_DINT(MCS.F_CallSoFunction(
            sLibName := 'libMotorITF',
            sFuncName := 'MotorITF_Initialize',
            pParam := ADR(diInitResult)));
        xInitialized := (diInitCallStatus = 0) AND (diInitResult = 1);
    END_IF

    IF xInitialized THEN
        diCycleCallStatus := TO_DINT(MCS.F_CallSoFunction(
            sLibName := 'libMotorITF',
            sFuncName := 'MotorITF_CycleUpdate',
            pParam := 0));
        GVL_MotorITF.xRuntimeReady := diCycleCallStatus = 0;
    END_IF
END_IF

// C++ accesses the mapped PDO fields directly. Clear only when unavailable.
IF NOT GVL_MotorITF.xRuntimeReady THEN
    FOR iDrive := 1 TO 22 DO
        GVL_FTS_PDO.FTSOutput.RxPDO[iDrive].SubPDO1 := 0;
        GVL_FTS_PDO.FTSOutput.RxPDO[iDrive].SubPDO2 := 0;
        GVL_FTS_PDO.FTSOutput.RxPDO[iDrive].SubPDO3 := 0;
        GVL_FTS_PDO.FTSOutput.RxPDO[iDrive].SubPDO4 := 0;
        GVL_FTS_PDO.FTSOutput.RxPDO[iDrive].SubPDO5 := 0;
        GVL_FTS_PDO.FTSOutput.RxPDO[iDrive].SubPDO6 := 0;
        GVL_FTS_PDO.FTSOutput.RxPDO[iDrive].SubPDO7 := 0;
        GVL_FTS_PDO.FTSOutput.RxPDO[iDrive].SubPDO8 := 0;
    END_FOR;
END_IF;
