// PATH: _root/Device/Plc Logic/Application/POUs/010AxisBase/FB_AxisAction/SetAxisCmd
// === DECLARATION ===
METHOD SetAxisCmd : DINT
VAR_INPUT
	moverID	: UINT;
	torque	: INT;
	position	: DINT;
	velocity	: DINT;
	road_id     : UDINT;
END_VAR
VAR
    param : ST_MotorAxisCmd;
END_VAR
// === IMPLEMENTATION ===
SetAxisCmd := -1;
IF GVL_MotorITF.xEnableCalls AND GVL_MotorITF.xRuntimeReady AND SIZEOF(param) = 16 THEN
    param.mover_id := moverID;
    param.torque := torque;
    param.position := position;
    param.velocity := velocity;
    param.road_id := road_id;
    SetAxisCmd := TO_DINT(MCS.F_CallSoFunction(sLibName := 'libMotorITF', sFuncName := 'MotorITF_SetAxisCmd', pParam := ADR(param)));
END_IF;
