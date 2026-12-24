// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_StationList/SetDisable
// === DECLARATION ===
METHOD SetDisable : BOOL
VAR_INPUT
	StationID				: INT;
END_VAR

// === IMPLEMENTATION ===
IF  ADR(EnableList[ StationID] )<>0 THEN
	 EnableList[ StationID] 							:= FALSE;
	 SetDisable										:= TRUE;
ELSE
	SetDisable										:= FALSE;
END_IF
