// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Axis/ST_RoadParameter
// === DECLARATION ===
TYPE ST_RoadParameter :
STRUCT
	nSysType: UINT;
	fRoadLenth: LREAL;
	aRoad: ARRAY[1..GVL_MC.cRoadNum] OF ST_Road;
END_STRUCT
END_TYPE

