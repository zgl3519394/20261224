// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Path/ST_Point
// === DECLARATION ===
TYPE ST_Point :
STRUCT
	///02.17
	nRoadID: UINT;
	fTime: LREAL;
	fPosition: LREAL;
	fVelocity: LREAL;
	fAccleration: LREAL;
	fDeceleration: LREAL;
	fbJerk: LREAL;
END_STRUCT
END_TYPE

