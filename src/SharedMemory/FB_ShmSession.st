// PATH: _root/Device/Plc Logic/Application/SharedMemory/FB_ShmSession
// === DECLARATION ===
FUNCTION_BLOCK FB_ShmSession
VAR_OUTPUT
    pData : POINTER TO ST_FTS_SharedMemory;
    xMapped : BOOL;
    Error : UDINT;
END_VAR
VAR
    hMemory : __XWORD;
    LocalData : ST_FTS_SharedMemory; // defaults and local storage if mapping failed
    i : UINT;
END_VAR
// === IMPLEMENTATION ===
// Called after HItf. Only diagnostics need a copy.
IF NOT xMapped THEN 
	RETURN; 
END_IF
pData^.Header.MonitorSeq := pData^.Header.MonitorSeq + 1;
pData^.Header.ActiveMovers := Control.ActiveMoverCount;
pData^.Header.RuntimeReady := GVL_MotorITF.xRuntimeReady;
pData^.LineMonitor := GVL_FTS_Status.LineMonitor;
FOR i := 1 TO 22 DO
    pData^.EcDiag.SlaveState[i] := GVL_FTS_PDO.FTSInput.TxPDO[i].comm_state;
END_FOR
pData^.Header.MonitorSeq := pData^.Header.MonitorSeq + 1;
