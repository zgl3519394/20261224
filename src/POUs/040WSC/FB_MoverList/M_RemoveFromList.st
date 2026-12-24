// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_MoverList/M_RemoveFromList
// === DECLARATION ===
METHOD M_RemoveFromList : INT
VAR
	I: INT;
END_VAR

// === IMPLEMENTATION ===
IF List[0] >= 1 THEN 
	M_RemoveFromList := List[1];   
	MEMCPY(ADR(List[1]),ADR(List[2]),SIZEOF(List)- 2 * SIZEOF(List[1])); 
	List[config.MAX_MOVER] := -1; 
	List[0] := List[0]-1; 
ELSE 
	M_RemoveFromList := -1;
END_IF
