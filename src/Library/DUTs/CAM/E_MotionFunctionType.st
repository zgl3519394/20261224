// PATH: _root/Device/Plc Logic/Application/Library/DUTs/CAM/E_MotionFunctionType
// === DECLARATION ===
{attribute 'qualified_only' := ''}
{attribute 'strict' := ''}
TYPE E_MotionFunctionType :
(
	MOTIONFUNCTYPE_NOTDEF,
	/// 1: polynom with order 1 
	MOTIONFUNCTYPE_POLYNOM1 := 1,
	/// 3: polynom with order 3 (rest <-> rest) 
	MOTIONFUNCTYPE_POLYNOM3 := 3,
	/// 5: polynom with order 5 (rest <-> rest) 
	MOTIONFUNCTYPE_POLYNOM5 := 5,
	/// 8: polynom with order 8 (rest <-> rest) 
	MOTIONFUNCTYPE_POLYNOM8 := 8,
	MOTIONFUNCTYPE_SINUSLINIE := 10,
	MOTIONFUNCTYPE_MODSINUSLINIE := 11
);
END_TYPE

