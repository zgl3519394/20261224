// PATH: _root/Device/Plc Logic/Application/POUs/010AxisBase/FB_TrackAction/RemoveTrack
// === DECLARATION ===
METHOD RemoveTrack : DINT
VAR_INPUT
	cmd : BOOL;
END_VAR
VAR
    param : DINT;
END_VAR
// === IMPLEMENTATION ===
RemoveTrack := -1;
IF GVL_MotorITF.xEnableCalls AND GVL_MotorITF.xRuntimeReady AND SIZEOF(param) = 4 THEN
    param := BOOL_TO_DINT(cmd);
    RemoveTrack := TO_DINT(MCS.F_CallSoFunction(sLibName := 'libMotorITF', sFuncName := 'MotorITF_RemoveTrack', pParam := ADR(param)));
END_IF;
