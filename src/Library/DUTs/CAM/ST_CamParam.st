// PATH: _root/Device/Plc Logic/Application/Library/DUTs/CAM/ST_CamParam
// === DECLARATION ===
TYPE ST_CamParam :
STRUCT
	bCamLoad: BOOL;
	bPeriodic: BOOL;
	nElements: UINT;
	nBuffNum: UINT;
	nPointType: UINT;
	aCamBuffer: ARRAY[0..9] OF ST_CamXYVA;
END_STRUCT
END_TYPE

