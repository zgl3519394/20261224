// PATH: _root/Device/Plc Logic/Application/GVLs/Control
// === DECLARATION ===
 {attribute 'qualified_only'}
VAR_GLOBAL
	vxFTSRef :ARRAY[1..GVL_MC.MAX_MOVER] OF ST_Axis;//创建用于规划动子位置的虚拟轴,自研模块使用
	BasicControl :REFERENCE TO ARRAY[1..Config.MAX_MOVER] OF basic_typ;//创建用于规划动子位置的虚拟轴
	BasicStatus :REFERENCE TO ARRAY[1..Config.MAX_MOVER] OF basic_feedback_typ;//创建用于规划动子位置的虚拟轴
	TransferRef :ARRAY[1..Config.MAX_TRANSFER] OF ST_Axis;//创建用于控制接驳线的轴
	TransferBasicControl :REFERENCE TO ARRAY[1..Config.MAX_TRANSFER] OF basic_typ;//创建用于规划接驳的位置规划虚拟轴
	TransferBasicStatus :REFERENCE TO ARRAY[1..Config.MAX_TRANSFER] OF basic_feedback_typ;//创建用于规划接驳的状态
	TransferCIA402Interface :ARRAY[1..Config.MAX_TRANSFER] OF cia402_interface;//创建用于规划动子位置的虚拟轴
	SysControl : REFERENCE TO sys_control_typ;
	TrackService : REFERENCE TO track_sevice_typ;
	ActiveMoverCount : UINT;
	SimulationMoverCount : UINT;
	WscControlWord : UDINT;
	HwDoSign :ARRAY[0..7] OF BOOL;
 	HwDiSign :ARRAY[0..7] OF BOOL;
	EmergencyStop : BOOL;
	EmergencyReset :BOOL;
	SimulationMode : BOOL;
	// add
	bClearFlag:BOOL;
	bResetFlag:BOOL;
END_VAR

VAR_GLOBAL
	TransferBasicPositioned :ARRAY[0..7] OF BOOL;
END_VAR

