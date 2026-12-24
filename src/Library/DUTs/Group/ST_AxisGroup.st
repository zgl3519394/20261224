// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Group/ST_AxisGroup
// === DECLARATION ===
TYPE ST_AxisGroup :
STRUCT
	/// Axis ID 
	nGroupId: DWORD;
	nCount: UINT;
	aAxis: ARRAY[1..GVL_MC.MAX_MOVER] OF ST_Axis;
END_STRUCT
END_TYPE

