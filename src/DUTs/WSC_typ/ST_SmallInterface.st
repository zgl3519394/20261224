// PATH: _root/Device/Plc Logic/Application/DUTs/WSC_typ/ST_SmallInterface
// === DECLARATION ===
TYPE ST_SmallInterface :
STRUCT
	//StationMode: EStationMode;
	ControlCmd						: EStationCMD;  ///  No mover , get mover ,give mover
	CmdValue						: DINT;	// 0  in process   , 1 done    
	Number							: DINT;	/// Number of mover 
	Parameter						: ARRAY[1..10] OF ST_SmallDescriptor;// mover ID and position 
END_STRUCT
END_TYPE

