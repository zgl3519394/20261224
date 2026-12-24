// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_StationList/Init
// === DECLARATION ===
METHOD Init : BOOL
VAR_INPUT
END_VAR

// === IMPLEMENTATION ===
FOR i:= 1 TO config.MAX_STATION DO
	EnableList[i]									:= TRUE;
END_FOR
