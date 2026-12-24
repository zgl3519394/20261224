// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Station/M_Station_ByPass
// === DECLARATION ===
METHOD M_Station_ByPass : BOOL
VAR_INPUT
END_VAR

// === IMPLEMENTATION ===
IF THIS^._MoversInLocation.List[0]>0 THEN
	FOR i:= 1 TO THIS^._MoversInLocation.List[0] DO
		iMoverTaken												:=_MoversInLocation.M_RemoveFromList();
		stMoversReadyToLeave.M_AddToList(iMoverTaken);
	END_FOR	
ELSE
	iMoverTaken														:=M_GetMover(); 
	IF iMoverTaken>0  AND THIS^._MoversInLocation.List[0]<=0 THEN
		stMoversReadyToLeave.M_AddToList(iMoverTaken);
	END_IF		
END_IF			 
iProcessSequence												:=0;		
