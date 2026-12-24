// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_StationList/CheckIfEnable
// === DECLARATION ===
METHOD CheckIfEnable : BOOL
VAR_INPUT
	StationID			: INT;
END_VAR

// === IMPLEMENTATION ===
IF  ADR(EnableList[ StationID] )<>0 THEN
	CheckIfEnable									:= EnableList[ StationID] ;
ELSE
	CheckIfEnable									:= FALSE;
END_IF
