// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Motion/ST_McLink
// === DECLARATION ===
/// road1 与 road2 的连接（接驳/摆渡）
TYPE ST_McLink :
STRUCT
	bActive: BOOL;
	nRoad1: UINT;
	/// TRUE: 连接点在 road1 的末端(p=L1)；FALSE: 在起点(p=0)
	bRoad1End: BOOL;
	nRoad2: UINT;
	/// TRUE: 连接点在 road2 的末端(p=L2)；FALSE: 在起点(p=0)
	bRoad2End: BOOL;
END_STRUCT
END_TYPE

