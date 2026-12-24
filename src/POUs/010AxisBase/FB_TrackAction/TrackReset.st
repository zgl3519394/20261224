// PATH: _root/Device/Plc Logic/Application/POUs/010AxisBase/FB_TrackAction/TrackReset
// === DECLARATION ===
METHOD TrackReset : DINT
VAR_INPUT
	Reset : BOOL;
END_VAR
VAR
    param : DINT;
END_VAR
// === IMPLEMENTATION ===
TrackReset := -1;
IF GVL_MotorITF.xEnableCalls AND GVL_MotorITF.xRuntimeReady AND SIZEOF(param) = 4 THEN
    param := BOOL_TO_DINT(Reset);
    TrackReset := TO_DINT(MCS.F_CallSoFunction(sLibName := 'libMotorITF', sFuncName := 'MotorITF_TrackReset', pParam := ADR(param)));
END_IF;
