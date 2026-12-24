// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_MoverList/M_RemoveFromListTail
// === DECLARATION ===
METHOD M_RemoveFromListTail : INT
VAR
	i: INT;
END_VAR

// === IMPLEMENTATION ===
IF List[0] >= 1 THEN 
	i := List[0];
	M_RemoveFromListTail := List[i]; 
	List[i] := 0;  
	List[config.MAX_MOVER] := -1; 
	List[0] := List[0]-1; 
ELSE 
	M_RemoveFromListTail := -1;
END_IF
