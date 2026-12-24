// PATH: _root/Device/Plc Logic/Application/POUs/010AxisBase/FB_AxisAction/GetAxisStatus
// === DECLARATION ===
METHOD GetAxisStatus : DINT
VAR_INPUT
	moverID	: UINT;
	{attribute 'Namespace' := 'FHSMaglev'}
	monitor	: POINTER TO MoverMonitorInfo;
END_VAR
VAR
    param : ST_MotorStatus;
END_VAR
// === IMPLEMENTATION ===
GetAxisStatus := -1;
IF GVL_MotorITF.xEnableCalls AND GVL_MotorITF.xRuntimeReady AND SIZEOF(param) = 16 AND monitor <> 0 AND moverID >= 1 AND moverID <= 256 AND SIZEOF(MoverMonitorInfo) = 24 THEN
    param.mover_id := moverID;
    param.monitor := monitor;
    GetAxisStatus := TO_DINT(MCS.F_CallSoFunction(sLibName := 'libMotorITF', sFuncName := 'MotorITF_GetAxisStatus', pParam := ADR(param)));
END_IF;
