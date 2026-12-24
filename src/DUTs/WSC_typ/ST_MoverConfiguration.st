// PATH: _root/Device/Plc Logic/Application/DUTs/WSC_typ/ST_MoverConfiguration
// === DECLARATION ===
TYPE ST_MoverConfiguration :
STRUCT
	StationList : ARRAY[1..config.MAX_MOVER] OF FB_StationList;
END_STRUCT
END_TYPE

