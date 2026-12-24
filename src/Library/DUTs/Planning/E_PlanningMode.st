// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Planning/E_PlanningMode
// === DECLARATION ===
{attribute 'qualified_only' := ''}
{attribute 'strict' := ''}
TYPE E_PlanningMode :
(
	PLANNINGMODE_NONE := 0,
	PLANNINGMODE_TSHAPED := 1,
	PLANNINGMODE_SSHAPED := 2,
	PLANNINGMODE_LINEAR := 3,
	/// 1: polynom with order 1 
	PLANNINGMODE_CAM := 10,
	/// 1: polynom with order 1 
	PLANNINGMODE_PLOYNOM3 := 11,
	/// 1: polynom with order 1 
	PLANNINGMODE_PLOYNOM5 := 12,
	/// 1: polynom with order 1 
	PLANNINGMODE_FOLLOW := 19,
	PLANNINGMODE_FOLLOWMASTER := 20
);
END_TYPE

