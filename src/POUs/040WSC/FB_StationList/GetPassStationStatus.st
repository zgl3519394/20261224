// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_StationList/GetPassStationStatus
// === DECLARATION ===
METHOD GetPassStationStatus : DWORD
VAR_INPUT
END_VAR

// === IMPLEMENTATION ===
ReturnValue 						:=0; 
	FOR i:=1 TO config.MAX_STATION DO
		IF EnableList[i] THEN
			ReturnValue		:= ReturnValue OR LREAL_TO_UDINT( EXPT(2,i));
		END_IF		
	END_FOR 
GetPassStationStatus		:= ReturnValue;
