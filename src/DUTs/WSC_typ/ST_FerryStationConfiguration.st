// PATH: _root/Device/Plc Logic/Application/DUTs/WSC_typ/ST_FerryStationConfiguration
// === DECLARATION ===
TYPE ST_FerryStationConfiguration :
STRUCT
	ID										: DINT; // stationID  
	Road_Length                             :REAL;
	Get_Road_Length                         :REAL;
	Give_Road_Length                        :REAL;
	StationMode								: EStationMode:=eStationMode.BYPASS_MODE;
	Velo									: REAL	:= 200000;// velo of Getting mover 
	Velo_area								: REAL	:=100000; // velo in cure area
	Velo_Process							: REAL	:= 100000;// Velo iwhile scanning  (Station_Mode_Velo )
	Acc										: REAL 	:= 10000000;
	Dec										: REAL 	:= 10000000;
	Jerk									: REAL 	:= 100000000;
	Gap										: REAL 	:= 50000;
	NumPositions							: INT := 1; 
	UpDockDir                           	: INT := 11;//11:SS 12:SE 21:ES 22:EE
	DownDockDir                          	: INT := 11;//11:SS 12:SE 21:ES 22:EE
	IsSimulation                            : BOOL:= FALSE;
	PositionStart							: REAL;
	PositionEnd								: REAL;
	PositionValidWord						: INT;// bit0=true, enable the first position.
	Road_id                                 : UINT;//RoadID
	Get_Road_id                             :UINT;
	Give_Road_id                            :UINT;
	PositionsPara							: ARRAY[1..10] OF Data_Basic;
END_STRUCT
END_TYPE

