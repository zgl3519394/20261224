// PATH: _root/Device/Plc Logic/Application/POUs/010AxisBase/FB_TrackAction/InitTrack
// === DECLARATION ===
METHOD InitTrack : DINT
VAR_INPUT
	cmd :BOOL;
END_VAR
VAR
    param : DINT;
END_VAR
// === IMPLEMENTATION ===
InitTrack := -1;
IF GVL_MotorITF.xEnableCalls AND GVL_MotorITF.xRuntimeReady AND SIZEOF(param) = 4 THEN
    param := BOOL_TO_DINT(cmd);
    InitTrack := TO_DINT(MCS.F_CallSoFunction(sLibName := 'libMotorITF', sFuncName := 'MotorITF_InitTrack', pParam := ADR(param)));
END_IF;
