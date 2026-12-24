// PATH: _root/Device/Plc Logic/Application/GVLs/Config
// === DECLARATION ===
{attribute 'qualified_only'}
VAR_GLOBAL
	LineType : UINT := 3;//1:分叉线 2:直线 3环行
	PeriodPosition :UDINT:=5312000;//线体循环长度  
	firmPath :ARRAY [0..9] OF  STRING(255);
END_VAR
VAR_GLOBAL CONSTANT
	ACTIVE_EXIO: BOOL := FALSE;//激活外部IO
	ACTIVE_EXPLC_ESTOP : BOOL := TRUE;//激活外部工站急停信号
	MAX_MOVER: UINT := 250;//虚拟动子的数目
	MAX_TRANSFER : UINT := 2;//接驳线的个数
	MAX_SDO_BUFFER : UINT := 20;
	MAX_STATION : UINT := 10;//工站个数
	SDO_DONE : UDINT := 65535;
	SDO_ERROR : UDINT := 32768;

	ScannerIP     : STRING := '192.168.1.100'; 
END_VAR
