// PATH: _root/Device/Plc Logic/Application/POUs/010AxisBase/FB_TrackAction/DynamicDeleteMover
// === DECLARATION ===
METHOD DynamicDeleteMover : DINT
VAR_INPUT
	roadID	: UINT;
	cmd	: BOOL;
END_VAR
VAR
    param : ST_MotorRoadCommand;
END_VAR
// === IMPLEMENTATION ===
DynamicDeleteMover := -1;
IF GVL_MotorITF.xEnableCalls AND GVL_MotorITF.xRuntimeReady AND SIZEOF(param) = 8 THEN
    param.road_id := roadID;
    param.cmd := BOOL_TO_DINT(cmd);
    DynamicDeleteMover := TO_DINT(MCS.F_CallSoFunction(sLibName := 'libMotorITF', sFuncName := 'MotorITF_DynamicDeleterMover', pParam := ADR(param)));
END_IF;
