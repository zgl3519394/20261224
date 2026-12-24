// PATH: _root/Device/Plc Logic/Application/POUs/010AxisBase/FB_AxisAction/AddMover
// === DECLARATION ===
METHOD AddMover : DINT
VAR_INPUT
	moverID : UINT;
END_VAR
VAR
    param : UINT;
END_VAR
// === IMPLEMENTATION ===
AddMover := -1;
IF GVL_MotorITF.xEnableCalls AND GVL_MotorITF.xRuntimeReady AND SIZEOF(param) = 2 THEN
    param := moverID;
    AddMover := TO_DINT(MCS.F_CallSoFunction(sLibName := 'libMotorITF', sFuncName := 'MotorITF_AddMover', pParam := ADR(param)));
END_IF;
