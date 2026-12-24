// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Group/ST_GroupRef
// === DECLARATION ===
TYPE ST_GroupRef :
STRUCT
	/// Axis ID 
	nGroupId: UINT;
	nCount: UINT;
	eGroupType: E_GroupType;
	/// Axis ID 
	aAxisId: ARRAY[1..GVL_MC.MAX_MOVER] OF ST_GroupAxisRef;
END_STRUCT
END_TYPE

