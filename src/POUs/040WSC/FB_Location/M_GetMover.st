// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Location/M_GetMover
// === DECLARATION ===
METHOD M_GetMover : INT

// === IMPLEMENTATION ===
IF pLocationAhead1 <> 0  AND EnableGetMover THEN 
	M_GetMover := pLocationAhead1^.M_GiveMover(); 
END_IF 
