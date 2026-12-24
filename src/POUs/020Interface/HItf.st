// PATH: _root/Device/Plc Logic/Application/POUs/020Interface/HItf
// === DECLARATION ===
PROGRAM HItf
VAR
    xFoeMaintenance : BOOL := FALSE;
    sFoeRemoteFilename : STRING(80);
END_VAR
VAR
    hmiSdoChannel : ST_MotorSdoChannel;
    fbHmiSdo : FB_SdoReadWrite;
    xEnableHmiSdo : BOOL := FALSE;
END_VAR
VAR CONSTANT
	MAX_SDO_BUFFER: UINT := 10;
	SDO_DONE: UDINT := 65535;
	SDO_ERROR: UDINT := 32768;
END_VAR
VAR
	HMIcmd: REFERENCE TO hmi_command_typ;
	HMIPara: REFERENCE TO hmi_parameter_typ;
	HMISdo: REFERENCE TO hmi_sdo_typ;
	HMIState : REFERENCE TO hmi_run_status_typ;
	HMIFoe : REFERENCE TO hmi_foe_typ;
	ScannerCmd: REFERENCE TO scanner_moveid_cmd_typ;
	ScannerPara: REFERENCE TO scanner_moveid_para_typ;
	ScannerState: REFERENCE TO scanner_moveid_state_typ;
	HMISimState: REFERENCE TO ARRAY[1..256] OF hmi_state_typ;

	CheckFunStandardPar : ARRAY [1..5] OF ST_MotorSdoRequest;//用于参数校验的标准参数
	CheckFunSDOBuffer : ARRAY [1..999] OF ST_MotorSdoRequest;//用于读取参数的值
	CheckFun : checkInterface;//控制接口
	check_para_step : UINT;
	check_lane_num : UINT;
	check_para_num : UINT;
	check_sum_count : UINT;
	check_read_sdo_index : UINT;
	check_read_sdo_state_index : UINT;
	i: UINT;
	j: UINT;
	m : UINT;
	start_index : UINT;
    end_num : UINT;
    bWrite_index : BOOL; 
	bFoeError: BOOL;
	fbFirmWare: FB_FirmwareDownload;
	binitflag : BOOL;
	initDelay : TON;
	///read jason
	_bLoaded: BOOL;
	_bLoad: BOOL;
	_nStep: INT;
	_nArraySize: UINT;
	_nIndex: UINT;
	_pathIndex :UDINT;
	_sJsonRoot: SJsonValue;
	_sJsonProp: SJsonValue;
	_sJsonSubRoot: SJsonValue;
	_pJsonValue: SJsonValue;
    sFoePathConfig : STRING(255) := '/opt/SinsegyeRTE/config/foe_upgrade_file_path.json';
	_fbTrig: R_TRIG;
	_fbJson: FB_JsonDomParser;
	_fbDoneTon: TON;
	readjsonerror : HRESULT;
END_VAR
VAR
    uiExTraceCycles : UINT;
    xExTrace : BOOL;
END_VAR
// === IMPLEMENTATION ===
IF uiExTraceCycles < 1502 THEN uiExTraceCycles := uiExTraceCycles + 1; END_IF;
xExTrace := (uiExTraceCycles <= 2) OR (uiExTraceCycles = 1500) OR (uiExTraceCycles = 1501);
IF xExTrace THEN F_ExDeviceTrace('HItf enter'); END_IF;
// Direct HMI aliases. Bind before any action reads them.
HMIcmd REF= GVL_Shm.Session.pData^.HItf.HMIcmd;
HMIPara REF= GVL_Shm.Session.pData^.HItf.HMIPara;
HMISdo REF= GVL_Shm.Session.pData^.HItf.HMISdo;
HMIState REF= GVL_Shm.Session.pData^.HItf.HMIState;
HMIFoe REF= GVL_Shm.Session.pData^.HItf.HMIFoe;
ScannerCmd REF= GVL_Shm.Session.pData^.HItf.ScannerCmd;
ScannerPara REF= GVL_Shm.Session.pData^.HItf.ScannerPara;
ScannerState REF= GVL_Shm.Session.pData^.HItf.ScannerState;
HMISimState REF= GVL_Shm.Session.pData^.HItf.HMISimState;

//重启系统服务器
IF NOT(binitflag)THEN
	_bLoad := TRUE;
	initDelay.IN := TRUE;
	binitflag := TRUE;
	CheckFunStandardPar[1].index := 8204;//校验模组版本号
	CheckFunStandardPar[2].index := 8204;
	CheckFunStandardPar[3].index := 8204;
	CheckFunStandardPar[4].index := 8204;
	CheckFunStandardPar[1].subindex := 10;//DSP大版本号
	CheckFunStandardPar[2].subindex := 14;//DSP小版本号
	CheckFunStandardPar[3].subindex := 11;//FPGA版本号
	CheckFunStandardPar[4].subindex := 7;//编码器版本号
END_IF
initDelay(PT := T#30S);
IF initDelay.Q THEN
	ReadJson();
		FOE();
END_IF
IF bWrite_index THEN
	FOR i:= 0 TO end_num BY 1 DO
		HMIFoe.Para.lane_id[i] := i+start_index;
	END_FOR
	bWrite_index :=FALSE;
END_IF
(* Consume the legacy HMI command without restarting the runtime. *)
control.SysControl.Command.reset_system := FALSE;
control.WscControlWord.0 := HMIcmd.line_stop;
control.WscControlWord.1 := (HMIcmd.track_init OR HMIcmd.track_remove);
control.WscControlWord.2 := HMIcmd.track_power;
//control.WscControlWord.3 := (HMIcmd.track_reset OR control.SysControl.Command.reset_track);
control.WscControlWord.4 := HMIcmd.line_estop;
control.WscControlWord.5 := HMIcmd.line_halt;
control.WscControlWord.6 := HMIcmd.line_start;
control.WscControlWord.7 := HMIcmd.track_power_off;
control.WscControlWord.8 := HMIcmd.track_fresh;
control.WscControlWord.9 := HMIcmd.system_fresh;
control.WscControlWord.10 := HMIcmd.station_fresh;
control.WscControlWord.11 := HMIcmd.mover_fresh;
control.WscControlWord.12 := HMIcmd.line_active;
control.WscControlWord.13 := HMIcmd.line_simulation;
HMIcmd.line_start;
HMIcmd.line_stop;
HMIcmd.track_reset;
//add
IF control.bClearFlag THEN
	HMIcmd.line_start:=FALSE;
	HMIcmd.line_stop:=FALSE;	
	control.bClearFlag:=FALSE;
END_IF

//=====================================
IF HMICmd.track_init THEN
	control.SysControl.Command.init_track := TRUE;
	HMICmd.track_init := FALSE;
END_IF

IF HMICmd.track_remove THEN
	control.SysControl.Command.remove_track := TRUE;
	HMICmd.track_remove := FALSE;
END_IF

IF HMIcmd.line_simulation THEN
	control.SimulationMode := TRUE;
	FOR i:=1 TO control.SimulationMoverCount BY 1 DO
		HMISimState[i].axis_position := LREAL_TO_DINT(Control.BasicStatus[i].Status.ActPosition);
		HMISimState[i].axis_road_id := UDINT_TO_UINT(Control.BasicStatus[i].Status.RoadID);
	END_FOR
	
ELSE
	control.SimulationMode := FALSE;
	control.SimulationMoverCount := 0;
END_IF
ServoPara();//对伺服参数进行读写操作
CheckPara();//对模组的参数进行校验
IF HMIcmd.track_reset THEN
	control.SysControl.Command.reset_track := TRUE;
	control.bResetFlag:=TRUE;
	HMIcmd.track_reset := FALSE;
END_IF


//根据运行状态切换状态
CASE control.SysControl.Status.running_status OF
	0:
		HMIState.response_mode := HMIPara.control_mode;

	1: 
		HMIState.response_mode := 2;
		HMIState.running_status := 1;
		
	2:
		HMIState.response_mode := HMIPara.control_mode;
		HMIState.running_status := 2;
		
	3:
		HMIState.response_mode := HMIPara.control_mode;
		HMIState.running_status := 4;
END_CASE

IF xExTrace THEN F_ExDeviceTrace('HItf end'); END_IF;
GVL_Shm.Session(); // publish diagnostics
