// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Station
// === DECLARATION ===
FUNCTION_BLOCK FB_Station EXTENDS FB_Location
VAR_INPUT	
	CMD_FTS						: ST_SmallInterface; 
	Compensition				: ARRAY[1..config.MAX_MOVER] OF LREAL;
END_VAR
VAR_IN_OUT	
	StationList                 : ARRAY[1..config.MAX_MOVER] OF FB_StationList;
END_VAR
VAR_OUTPUT	
	RET_FTS						: ST_SmallInterface;//linked status of commands to this station 
	ConfigurationAct			: ST_StationConfiguration;// Actual configration
END_VAR
VAR	
	ConfigurationSet			: ST_StationConfiguration; //Request configration
	iProcessSequence			: INT;	
	iMoversInProcess			: INT;
	iMoverTaken					: INT;
	iMoverID                    : INT;
	IsAllMoversInPosition		: BOOL;
	IsAllMoversDisable		    : BOOL;
	IsAllMoversEnable           : BOOL;
	IsAllMoversSwitchDone       : BOOL;
	IsSimulationMode			: BOOL ;//:= TRUE;
	IsIncDistance                : BOOL;
	tonSimulation				: TON;
END_VAR

 VAR
	iValidPositions							: INT;
	iNumMoversAvailable						: INT;
	iNumMoverRequired						: INT;
	iNumMoverGetIntoProcess					: INT;
	iNumMoverGetIntoProcessAct				: INT;
	rtrigInRange							: ARRAY[1..config.MAX_MOVER] OF R_TRIG;
	ftrigInRange							: ARRAY[1..config.MAX_MOVER] OF F_TRIG;
	IsInRange								: ARRAY[1..config.MAX_MOVER] OF BOOL;
	rtrigInProcess							: ARRAY[1..config.MAX_MOVER] OF R_TRIG; 
	IsInProcess								: ARRAY[1..config.MAX_MOVER] OF BOOL;
	DistanceBefore							: LREAL:=50;
	DistanceAfter							: LREAL:=50;
	tonTimeOut								: TON;
	tonResetStopCmd						    : TON;
	tonCutPower						        : TON;	
	tonPowerOn                              : TON;
	IndexOfPosition							: INT;
	iResettingSequence						: INT;
	iHaltSequence						    : INT;
	iStopSequence                           : INT;
END_VAR
VAR
    xResetCapacityLogged : BOOL;
END_VAR
VAR_INPUT
    iResetStationNumber : INT;
END_VAR

// === IMPLEMENTATION ===
pLocationThis									:=THIS;
IsInProcessing									:=_MoversInLocation.P_NumInList<>0;
IsIdle											:= _MoversInLocation.P_NumInList=0 AND stMoversReadyToLeave.P_NumInList=0;
FOR i := 0 TO config.MAX_MOVER DO 
	MoverList[i].nMoverIDInStation				:= _MoversInLocation.List[i]; 
	MoverList[i].nMoverIDReady					:= stMoversReadyToLeave.List[i]; 
END_FOR
