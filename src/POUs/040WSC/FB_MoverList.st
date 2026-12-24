// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_MoverList
// === DECLARATION ===
FUNCTION_BLOCK FB_MoverList IMPLEMENTS I_MoverList
VAR_OUTPUT
	List									: ARRAY[0..config.MAX_MOVER] OF INT;
END_VAR
VAR
	i :UINT;
END_VAR

// === IMPLEMENTATION ===

