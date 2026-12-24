// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_MoverList/M_RecycleDown
// === DECLARATION ===
METHOD M_RecycleDown : BOOL
VAR
	iTemp: INT;
END_VAR
// === IMPLEMENTATION ===
iTemp							:= List[config.MAX_MOVER];
MEMCPY(ADR(List[2]),ADR(List[1]),SIZEOF(List)-SIZEOF(List[1])*2);
List[1]							:=iTemp;
M_RecycleDown					:= TRUE;
