// PATH: _root/Device/Plc Logic/Application/POUs/020Interface/HItf/FOE
// === IMPLEMENTATION ===
IF HMIFoe.Command.execute THEN
	fbFirmWare.bExecute := TRUE;
	fbFirmWare.updateLaneID(laneID := HMIFoe.Para.lane_id);
	HMIFoe.Command.execute := FALSE;
END_IF

IF HMIFoe.Command.sdo_write THEN
	fbFirmWare.bWriteSDO := TRUE;
	fbFirmWare.updateLaneID(laneID := HMIFoe.Para.lane_id);
	HMIFoe.Command.sdo_write := FALSE;
END_IF

IF HMIFoe.Command.reset THEN
	fbFirmWare.bReset := TRUE;
	HMIFoe.Command.reset := FALSE;
END_IF

fbFirmWare.dwPassword := 12345;

fbFirmWare.nSdoData := HMIFoe.Para.pre_data;
fbFirmWare.nSdoData1 := HMIFoe.Para.pre_data1;

IF HMIFoe.Para.file_path_index < 10 THEN
	fbFirmWare.sFilePath := config.firmPath[HMIFoe.Para.file_path_index];
ELSE
	fbFirmWare.sFilePath := config.firmPath[0];
END_IF
fbFirmWare(xMaintenanceEnabled := xFoeMaintenance AND NOT GVL_MotorITF.xEnableCalls
    AND NOT SdoRW.xEnableMotorSdo AND NOT xEnableHmiSdo,
    usiMaster := SdoRW.usiMotorSdoMaster, sRemoteFilename := sFoeRemoteFilename);
bFoeError := fbFirmWare.bError;
HMIFoe.Status.act_process := fbFirmWare.nProgress;
HMIFoe.Status.error_id := fbFirmWare.nErrorId;
HMIFoe.Status.step := fbFirmWare.nStep;
HMIFoe.Status.updata_count := fbFirmWare.nDoneCount;
IF HMIFoe.Status.step <> 0 THEN
	fbFirmWare.bWriteSDO := FALSE;
	fbFirmWare.bExecute := FALSE;
END_IF

IF HMIFoe.Status.step <> 99 THEN
	fbFirmWare.bReset := FALSE;
END_IF
