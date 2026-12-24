// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_MoverList/M_CopyList
// === DECLARATION ===
METHOD M_CopyList : BOOL
VAR_INPUT
	ListToCopy: ARRAY[0..config.MAX_MOVER] OF INT;
END_VAR

// === IMPLEMENTATION ===
List := ListToCopy; 
