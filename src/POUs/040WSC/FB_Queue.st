// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Queue
// === DECLARATION ===
FUNCTION_BLOCK FB_Queue EXTENDS FB_Location
VAR_INPUT
	pLocationAhead2						: POINTER TO FB_Location;
END_VAR
VAR
	_Configuration			: ST_QueueConfiguration;
END_VAR
VAR
	pLocationAhead 							: ARRAY[1..2] OF POINTER TO FB_Location;
	LocationNumber							: UINT;
	iProcessSequence						: INT;
	iStartSequence						    : INT;
	iResettingSequence						: INT;
	rtrigInRange							: ARRAY[1..config.MAX_MOVER] OF R_TRIG;
	ftrigInRange							: ARRAY[1..config.MAX_MOVER] OF F_TRIG;
	IsInRange								: ARRAY[1..config.MAX_MOVER] OF BOOL;
	MoverIDTaken							: ARRAY[1..config.MAX_MOVER] OF INT;
	iMoverTaken								: INT;
	iMoverID                    			: INT;
	iLocationTaken							: INT;
	iHaltSequence						    : INT;
	iStopSequence                           : INT;
	tonResetStopCmd						    : TON;
	tonCutPower						        : TON;	 
	tonPowerOn						        : TON;	 
END_VAR

// === IMPLEMENTATION ===
FOR i := 0 TO config.MAX_MOVER DO 
	MoverList[i].nMoverIDInStation			:= _MoversInLocation.List[i]; 
	MoverList[i].nMoverIDReady				:= stMoversReadyToLeave.List[i]; 	
END_FOR
 pLocationThis:=THIS;
