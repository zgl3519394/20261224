// PATH: _root/Device/Plc Logic/Application/POUs/010AxisBase/FB_TrackAction/InitLitePosition
// === DECLARATION ===
METHOD InitLitePosition : DINT
VAR_INPUT
	cmd :BOOL;
END_VAR
VAR
    param : DINT;
END_VAR
// === IMPLEMENTATION ===
InitLitePosition := -1;
IF GVL_MotorITF.xEnableCalls AND GVL_MotorITF.xRuntimeReady AND SIZEOF(param) = 4 THEN
    param := BOOL_TO_DINT(cmd);
    InitLitePosition := TO_DINT(MCS.F_CallSoFunction(sLibName := 'libMotorITF', sFuncName := 'MotorITF_InitLitePosition', pParam := ADR(param)));
END_IF;
