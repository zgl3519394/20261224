// PATH: _root/Device/Plc Logic/Application/Library/DUTs/CAM/ST_CamCollection
// === DECLARATION ===
TYPE ST_CamCollection :
STRUCT
	/// 新数据 
	bPeriodic: BOOL;
	bMasterAbsolute: BOOL;
	bSlaveAbsolute: BOOL;
	nPointType: UINT;
	nElements: UINT;
	nMasterId: UINT;
	nTableId: UDINT;
	///从轴周期
	fSlaveCycle: LREAL;
	fMasterStartPos: LREAL;
	fMasterEndPos: LREAL;
	fSlaveStartPos: LREAL;
	fSlaveEndPos: LREAL;
	fMasterMaxVelo: LREAL;
	stCamXY: ST_CamXY;
	astCamXYVA: ARRAY[0..255] OF ST_CamXYVA;
END_STRUCT
END_TYPE

