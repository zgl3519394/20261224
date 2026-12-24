// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Motion/ST_McFrame
// === DECLARATION ===
/// 动子的一维路径坐标框架（与 road 本地坐标解耦）
TYPE ST_McFrame :
STRUCT
	nSegCount: UINT;
	/// 环形：单段，s 不取模（展开坐标）
	bCyclic: BOOL;
	fPeriod: LREAL;
	fSMin: LREAL;
	fSMax: LREAL;
	aSeg: ARRAY[1..GVL_Motion.cMaxSeg] OF ST_McRoadSeg;
END_STRUCT
END_TYPE

