// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Location
// === DECLARATION ===
FUNCTION_BLOCK FB_Location IMPLEMENTS I_Location
VAR_INPUT
	ID											: INT;
	EnableGetMover								: BOOL:=TRUE;
	pLocationAhead1							: POINTER TO FB_Location;
END_VAR
VAR_OUTPUT
	stMoversReadyToLeave						: FB_MoverList; //element zero holds the number of finished movers	
	pLocationThis								: POINTER TO FB_Location;  // pointers of This fucntion block 
	IsInProcessing								: BOOL;
	IsIdle										: BOOL;
END_VAR
VAR
	_MoversInLocation							: FB_MoverList;
	MoverList									: ARRAY[0..config.MAX_MOVER] OF ST_List;
	i,j,k										: INT;
	position_dead_zone                          :LREAL := 2000;
END_VAR

// === IMPLEMENTATION ===
FOR i := 0 TO config.MAX_MOVER DO 
	MoverList[i].nMoverIDInStation				:= _MoversInLocation.List[i]; 
	MoverList[i].nMoverIDReady					:= stMoversReadyToLeave.List[i]; 
END_FOR
