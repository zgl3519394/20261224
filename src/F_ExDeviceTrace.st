// PATH: _root/Device/Plc Logic/Application/F_ExDeviceTrace
// === DECLARATION ===
FUNCTION F_ExDeviceTrace : BOOL
VAR_INPUT
    sMessage : STRING(120);
END_VAR
// === IMPLEMENTATION ===
CmpLog.LogAdd(hLogger := CmpLog.LogConstants.LOG_STD_LOGGER,
    stCmpName := 'ExDeviceTrace',
    diClassID := UDINT_TO_DINT(CmpLog.LogClass.LOG_INFO),
    diErrorID := 0, diInfoID := 0, stInfo := sMessage);
F_ExDeviceTrace := TRUE;
