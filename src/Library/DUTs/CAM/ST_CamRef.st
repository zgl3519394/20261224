// PATH: _root/Device/Plc Logic/Application/Library/DUTs/CAM/ST_CamRef
// === DECLARATION ===
TYPE ST_CamRef :
STRUCT
	nCamTableID: UINT;
	nMasterID: UINT;
	nElements: UINT;
	nPointType: UINT;
	///ePointType   :E_PointType;
	fStartPos: LREAL;
	fEndPos: LREAL;
	fMasterMaxVelo: LREAL;
	pPointArry: POINTER TO BYTE;
	sCAMName: STRING;
END_STRUCT
END_TYPE

