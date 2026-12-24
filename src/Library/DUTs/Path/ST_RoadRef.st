// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Path/ST_RoadRef
// === DECLARATION ===
TYPE ST_RoadRef :
STRUCT
	nMoverCounter: UINT;
	fLength: LREAL;
	pFirstAixs: POINTER TO ST_Axis := 0;
	pLastAixs: POINTER TO ST_Axis := 0;
	aNode: ARRAY[1..GVL_MC.MAX_MOVER] OF ST_Node;
END_STRUCT
END_TYPE

