// PATH: _root/Device/Plc Logic/Application/POUs/010AxisBase/FB_AxisAction/SwitchMoverRoad
// === DECLARATION ===
METHOD SwitchMoverRoad : INT
VAR_INPUT
	moverID : UINT;
	RoadID : UINT;
END_VAR
VAR
    param : ST_MotorSwitchRoad;
END_VAR
// === IMPLEMENTATION ===
SwitchMoverRoad := 0;
IF GVL_MotorITF.xEnableCalls AND GVL_MotorITF.xRuntimeReady AND SIZEOF(param) = 8 THEN
    param.mover_id := moverID;
    param.road_id := RoadID;
    param.status := -1;
    IF TO_DINT(MCS.F_CallSoFunction(sLibName := 'libMotorITF', sFuncName := 'MotorITF_SwitchRoadWithStatus', pParam := ADR(param))) = 0 AND param.status = 1 THEN
        SwitchMoverRoad := 1;
    END_IF;
END_IF;
