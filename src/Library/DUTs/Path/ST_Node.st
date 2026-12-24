// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Path/ST_Node
// === DECLARATION ===
TYPE ST_Node :
STRUCT
	/// Axis ID 
	nAxisId: DWORD;
	pMover: POINTER TO ST_Axis := 0;
	pPremover: POINTER TO ST_Axis := 0;
	pAftermover: POINTER TO ST_Axis := 0;
END_STRUCT
END_TYPE

