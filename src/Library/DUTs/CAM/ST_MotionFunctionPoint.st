// PATH: _root/Device/Plc Logic/Application/Library/DUTs/CAM/ST_MotionFunctionPoint
// === DECLARATION ===
TYPE ST_MotionFunctionPoint :
STRUCT
	nPointIndex: UDINT;
	nNextPointIndex: UDINT;
	eFunctionType: E_MotionFunctionType;
	ePointType: E_MotionPointType;
	/// X 
	MasterPos: LREAL;
	/// Y 
	SlavePos: LREAL;
	/// Y' 
	SlaveVelo: LREAL;
	/// Y'' 
	SlaveAcc: LREAL;
	/// Y''' 
	SlaveJerk: LREAL;
END_STRUCT
END_TYPE

