// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Axis/ST_AxisParameter
// === DECLARATION ===
TYPE ST_AxisParameter :
STRUCT
	/// Axis ID 
	nAxisId: DWORD;
	fLength: LREAL;
	fClampLength: LREAL;
	fGap: LREAL;
	stRoadParam: ST_RoadParameter;
	stDynamicDefault: ST_DynamicDefaultAxis;
END_STRUCT
END_TYPE

