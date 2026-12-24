// PATH: _root/Device/Plc Logic/Application/POUs/010AxisBase/FB_AxisAction/AxisPower
// === DECLARATION ===
METHOD AxisPower : DINT
VAR_INPUT
	moverID	: UINT;
	power	: BOOL;
END_VAR
VAR
    param : ST_MotorPower;
END_VAR
// === IMPLEMENTATION ===
AxisPower := -1;
IF GVL_MotorITF.xEnableCalls AND GVL_MotorITF.xRuntimeReady AND SIZEOF(param) = 8 THEN
    param.mover_id := moverID;
    param.power := BOOL_TO_DINT(power);
    AxisPower := TO_DINT(MCS.F_CallSoFunction(sLibName := 'libMotorITF', sFuncName := 'MotorITF_AxisPower', pParam := ADR(param)));
END_IF;
