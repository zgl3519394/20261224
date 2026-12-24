// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_MoverList/M_ReverseList
// === DECLARATION ===
METHOD M_ReverseList : BOOL
VAR
	TempList: ARRAY[0..config.MAX_MOVER] OF INT;
END_VAR
// === IMPLEMENTATION ===
TempList:=List;
FOR i:=1 TO config.MAX_MOVER DO
	List[i]						:=TempList[config.MAX_MOVER+1-i];
END_FOR
M_ReverseList					:= TRUE;
