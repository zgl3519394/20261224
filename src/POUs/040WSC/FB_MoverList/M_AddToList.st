// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_MoverList/M_AddToList
// === DECLARATION ===
METHOD M_AddToList : BOOL
VAR_INPUT
	IDToAdd: INT;
END_VAR

// === IMPLEMENTATION ===
List[0] 					:= List[0] +1; //list[0]代表当前链表的动子个数
List[List[0]] 				:= IDToAdd; 
