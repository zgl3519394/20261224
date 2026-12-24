// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Queue/M_Clearing
// === DECLARATION ===
METHOD M_Clearing : BOOL

// === IMPLEMENTATION ===
_MoversInLocation.M_ClearList(); 
stMoversReadyToLeave.M_ClearList(); 
iProcessSequence	:=0;
FOR i:=1 TO config.MAX_MOVER DO
		rtrigInRange[i](CLK:= FALSE);
		ftrigInRange[i](CLK:=FALSE); 	
END_FOR
