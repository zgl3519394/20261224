// PATH: _root/Device/Plc Logic/Application/DUTs/WSC_typ/ST_StationConfiguration
// === DECLARATION ===
TYPE ST_StationConfiguration :
STRUCT
	ID										: DINT; // stationID  
	Road_Length                             :REAL;
	StationMode								: EStationMode:=eStationMode.BYPASS_MODE;
	Velo									: REAL	:= 500000;// velo of Getting mover 
	Velo_area								: REAL	:=500000; // velo in cure area
	Velo_Process							: REAL	:= 100000;// Velo iwhile scanning  (Station_Mode_Velo )
	Acc										: REAL 	:= 1000000;
	Dec										: REAL 	:= 1000000;
	Jerk									: REAL 	:= 100000000;
	Gap										: REAL 	:= 50000;
	NumPositions							: INT := 1; 
	PositionStart							: REAL;
	PositionEnd								: REAL;
	IsPositionValidFromCMD					: BOOL:=FALSE;//   depends  the workposition is enable by command instead of  valid
	IsAutoGetMover                          : BOOL:=FALSE;//Auto get 
	IsAutoGiveMover							: BOOL:=FALSE;//auto give
	IsSimulation                            : BOOL:= false;
	PositionValidWord						: INT;// bit0=true, enable the first position.
	Road_id                                 : UINT;//RoadID
	Switch_Road_id                          : UINT;//T lane switch to target road
	PositionsPara							: ARRAY[1..10] OF Data_Basic;	
	ProcessingTime							: REAL;// time to process movers in milliseconds 
	TimeOutTime								: TIME:=T#100MS;//simulation out time
END_STRUCT
END_TYPE

