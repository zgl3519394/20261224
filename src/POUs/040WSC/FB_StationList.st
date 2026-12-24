// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_StationList
// === DECLARATION ===
FUNCTION_BLOCK FB_StationList
VAR_INPUT
	EnableList									: ARRAY [1..config.MAX_STATION] OF BOOL ;
	ResultList									: ARRAY [1..config.MAX_STATION] OF  INT;
END_VAR
VAR_OUTPUT
END_VAR
VAR
	i											: INT;	
	ReturnValue									: DWORD; // 20190219
END_VAR

// === IMPLEMENTATION ===

