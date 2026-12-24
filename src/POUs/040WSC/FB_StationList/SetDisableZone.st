// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_StationList/SetDisableZone
// === DECLARATION ===
METHOD SetDisableZone : BOOL
VAR_INPUT
	StationID_Start: DINT;
	StationID_End: DINT;
END_VAR

// === IMPLEMENTATION ===

FOR i:= DINT_TO_INT(StationID_Start ) TO DINT_TO_INT( StationID_End) DO
	EnableList[i]									:= FALSE;
END_FOR
