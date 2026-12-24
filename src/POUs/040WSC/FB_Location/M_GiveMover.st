// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Location/M_GiveMover
// === DECLARATION ===
METHOD M_GiveMover : INT

// === IMPLEMENTATION ===
IF stMoversReadyToLeave.List[0] >= 1 THEN 
	M_GiveMover := stMoversReadyToLeave.M_RemoveFromList(); 
ELSE 
	M_GiveMover := -1; 
END_IF
