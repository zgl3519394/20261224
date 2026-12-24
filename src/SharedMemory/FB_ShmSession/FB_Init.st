// PATH: _root/Device/Plc Logic/Application/SharedMemory/FB_ShmSession/FB_Init
// === DECLARATION ===
METHOD FB_Init : BOOL
VAR_INPUT
    bInitRetains : BOOL;
    bInCopyCode : BOOL;
END_VAR
VAR
    name : STRING(64) := 'RW_FTSSharedMemory_V2';
    size : __UXINT;
    rc : UDINT;
    fresh : BOOL;
    pView : POINTER TO ST_FTS_SharedMemory;
END_VAR
// === IMPLEMENTATION ===
// Startup only. No SysShm calls from the cyclic EtherCAT task.
pData := ADR(LocalData);
xMapped := FALSE;
size := SIZEOF(LocalData);
hMemory := SysShm.SysSharedMemoryOpen2(name, 0, ADR(size), ADR(rc));
IF rc = 16 THEN
    size := SIZEOF(LocalData);
    hMemory := SysShm.SysSharedMemoryCreate(name, 0, ADR(size), ADR(rc));
    fresh := rc = 0;
END_IF
Error := rc;
IF rc = 0 THEN
    IF hMemory = 16#FFFFFFFFFFFFFFFF THEN
        Error := 16#1001;
    ELSE
        IF size <> SIZEOF(LocalData) THEN
            Error := 16#1002;
        ELSE
            pView := SysShm.SysSharedMemoryGetPointer(hMemory, ADR(rc));
            IF (rc <> 0) OR (pView = 0) THEN
                Error := 16#1003;
            ELSIF NOT fresh AND (pView^.Header.LayoutId <> 2026121602) THEN
                Error := 16#1004;
            ELSE
                pView^.Header.Ready := 0;
                pView^ := LocalData; // discard stale commands before binding
                pData := pView;
                xMapped := TRUE;
            END_IF
        END_IF
        IF NOT xMapped THEN rc := SysShm.SysSharedMemoryClose(hMemory); END_IF
    END_IF
END_IF

// Bind before the first task, including when running without a Server.
Control.BasicControl REF= pData^.Control.BasicControl;
Control.BasicStatus REF= pData^.Control.BasicStatus;
Control.TransferBasicControl REF= pData^.Control.TransferBasicControl;
Control.TransferBasicStatus REF= pData^.Control.TransferBasicStatus;
Control.SysControl REF= pData^.Control.SysControl;
Control.TrackService REF= pData^.Control.TrackService;

pData^.Header.LayoutId := 2026121602;
pData^.Header.TotalBytes := SIZEOF(LocalData);
pData^.Header.MoverCapacity := Config.MAX_MOVER;
pData^.Header.TransferCapacity := Config.MAX_TRANSFER;
pData^.Header.ControlOffset := TO_UDINT(ADR(pData^.Control) - ADR(pData^.Header));
pData^.Header.HItfOffset := TO_UDINT(ADR(pData^.HItf) - ADR(pData^.Header));
pData^.Header.MonitorOffset := TO_UDINT(ADR(pData^.LineMonitor) - ADR(pData^.Header));
pData^.Header.EcOffset := TO_UDINT(ADR(pData^.EcDiag) - ADR(pData^.Header));
pData^.EcDiag.SlaveCount := 22;
IF xMapped THEN pData^.Header.Ready := 1; END_IF
FB_Init := TRUE;
