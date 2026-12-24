// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Location/M_ReadFirstMover
// === DECLARATION ===
METHOD M_ReadFirstMover : INT

// === IMPLEMENTATION ===
IF pLocationAhead1 <> 0    THEN 
	M_ReadFirstMover := stMoversReadyToLeave.M_GetFirstInList();
END_IF
