// PATH: _root/Device/Plc Logic/Application/Library/POUs/Planning/FB_TrajectoryPlanning
// === DECLARATION ===
FUNCTION_BLOCK FB_TrajectoryPlanning
VAR_INPUT
	strStartPoint: ST_Point;
	strEndPoint: ST_Point;
END_VAR
VAR
	_fTa: LREAL;
	_fTv: LREAL;
	_fTd: LREAL;
	_stTimeInfo: ST_TimeRef;
	_stPolynom5Factor: ST_Polynom5Factor;
END_VAR

// === IMPLEMENTATION ===

