// PATH: _root/Device/Plc Logic/Application/POUs/010AxisBase/FB_AxisAction/SwitchControlMode
// === DECLARATION ===
METHOD SwitchControlMode : DINT
VAR_INPUT
	moverID : UINT;
	controlMode : UINT;
END_VAR
VAR
    param : ST_MotorSwitchMode;
END_VAR
// === IMPLEMENTATION ===
SwitchControlMode := -1;
IF GVL_MotorITF.xEnableCalls AND GVL_MotorITF.xRuntimeReady AND SIZEOF(param) = 4 THEN
    param.mover_id := moverID;
    param.control_mode := controlMode;
    SwitchControlMode := TO_DINT(MCS.F_CallSoFunction(sLibName := 'libMotorITF', sFuncName := 'MotorITF_SwitchControlMode', pParam := ADR(param)));
END_IF;
