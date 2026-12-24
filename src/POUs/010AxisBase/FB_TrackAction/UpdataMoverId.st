// PATH: _root/Device/Plc Logic/Application/POUs/010AxisBase/FB_TrackAction/UpdataMoverId
// === DECLARATION ===
METHOD UpdataMoverId : DINT
VAR_INPUT
	execute: BOOL;
END_VAR
VAR
    param : DINT;
END_VAR
// === IMPLEMENTATION ===
UpdataMoverId := -1;
IF GVL_MotorITF.xEnableCalls AND GVL_MotorITF.xRuntimeReady AND SIZEOF(param) = 4 AND execute AND NOT oldUpMoverIDExecute THEN
    param := 1;
    UpdataMoverId := TO_DINT(MCS.F_CallSoFunction(sLibName := 'libMotorITF', sFuncName := 'MotorITF_UpdataMoverId', pParam := ADR(param)));
END_IF;
IF UpdataMoverId = 0 OR NOT execute THEN
    oldUpMoverIDExecute := execute;
END_IF;
