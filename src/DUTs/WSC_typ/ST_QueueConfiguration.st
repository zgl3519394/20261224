// PATH: _root/Device/Plc Logic/Application/DUTs/WSC_typ/ST_QueueConfiguration
// === DECLARATION ===
TYPE ST_QueueConfiguration :
STRUCT
	StationMode					: EStationMode:=eStationMode.BYPASS_MODE;
	Road_ID                     : UINT;
	Get_Road_ID               : ARRAY[1..2] OF UINT;
	Road_Length               : LREAL;
	Get_Road_Length           : ARRAY[1..2] OF LREAL;
	Pos							: LREAL;
	Velo						: LREAL := 500000;
	Acc							: LREAL := 1000000;
	Dec							: LREAL := 1000000;
	Jerk						: LREAL := 100000000;
	Gap							: LREAL := 50000;	
	Velo_area 					: LREAL := 500000;
	nNumMovers					: INT := UINT_TO_INT(config.MAX_MOVER); 
	ForkDir                   	: INT := 11;//11:SS 12:SE 21:ES 22:EE
END_STRUCT
END_TYPE

