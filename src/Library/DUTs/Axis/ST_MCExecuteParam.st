// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Axis/ST_MCExecuteParam
// === DECLARATION ===
TYPE ST_MCExecuteParam :
STRUCT
	fTargetVelocity: LREAL;
	eCommand: E_Command;
	ePlanningMode: E_PlanningMode;
	stStartPosition: ST_Point;
	stEndPosition: ST_Point;
END_STRUCT
END_TYPE

