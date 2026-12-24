// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_StationList/SetEnable
// === DECLARATION ===
METHOD SetEnable : BOOL
VAR_INPUT
		StationID									: INT;
END_VAR

// === IMPLEMENTATION ===
IF  ADR(EnableList[ StationID] )<>0 THEN
	 EnableList[ StationID] 							:= TRUE;
	 SetEnable										:= TRUE;
ELSE
	SetEnable										:= FALSE;
END_IF
