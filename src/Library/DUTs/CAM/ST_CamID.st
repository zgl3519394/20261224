// PATH: _root/Device/Plc Logic/Application/Library/DUTs/CAM/ST_CamID
// === DECLARATION ===
TYPE ST_CamID :
STRUCT
	bPeriodic: BOOL;
	bMasterAbsolute: BOOL;
	bSlaveAbsolute: BOOL;
	nElements: UINT;
	nPointType: UINT;
	pPointArry: POINTER TO BYTE;
	fMasterStartPos: LREAL;
	fMasterEndPos: LREAL;
	fSlaveStartPos: LREAL;
	fSlaveEndPos: LREAL;
	fMasterMaxVelo: LREAL;
END_STRUCT
END_TYPE

