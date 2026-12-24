// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Axis/ST_Mover
// === DECLARATION ===
TYPE ST_Mover :
STRUCT
	nId: DINT;
	nPhysicalId: DINT;
	nLoadBearing: DINT;
	nLength: DINT;
	nWidth: DINT;
	nClampLength: DINT;
	nClampwidth: DINT;
	nOffset: DINT;
	nMoverTolerance: DINT;
	nGap: DINT;
	nInitialPosition: DINT;
	nInitialRoad: DINT;
END_STRUCT
END_TYPE

