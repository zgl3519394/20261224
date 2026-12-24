// PATH: _root/Device/Plc Logic/Application/SharedMemory/FB_ShmSession/FB_Exit
// === DECLARATION ===
METHOD FB_Exit : BOOL
VAR_INPUT
    bInCopyCode : BOOL;
END_VAR
VAR
    rc : UDINT;
END_VAR
// === IMPLEMENTATION ===
IF xMapped AND NOT bInCopyCode THEN
    pData^.Header.Ready := 0;
    xMapped := FALSE;
    rc := SysShm.SysSharedMemoryClose(hMemory);
END_IF
FB_Exit := TRUE;
