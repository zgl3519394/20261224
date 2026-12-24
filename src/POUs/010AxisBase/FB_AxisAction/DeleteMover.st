// PATH: _root/Device/Plc Logic/Application/POUs/010AxisBase/FB_AxisAction/DeleteMover
// === DECLARATION ===
METHOD DeleteMover : DINT
VAR_INPUT
	moverID : UINT;
END_VAR
VAR
    param : UINT;
END_VAR
// === IMPLEMENTATION ===
DeleteMover := -1;
IF GVL_MotorITF.xEnableCalls AND GVL_MotorITF.xRuntimeReady AND SIZEOF(param) = 2 THEN
    param := moverID;
    DeleteMover := TO_DINT(MCS.F_CallSoFunction(sLibName := 'libMotorITF', sFuncName := 'MotorITF_DeleteMover', pParam := ADR(param)));
END_IF;
