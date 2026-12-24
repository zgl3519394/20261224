// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/WSC/STOPPING
// === DECLARATION ===
METHOD STOPPING : BOOL
VAR_INPUT
END_VAR

// === IMPLEMENTATION ===
IF IsStateChange THEN
	iStoppingSequence := 10;
END_IF

CASE iStoppingSequence OF
	10:
		IsReadyToAutoRun := FALSE;
		TonAborting.IN := FALSE;
		iStoppingSequence := 20;
		
	20:
		TonAborting.IN := TRUE;
		FOR i:= 1 TO config.MAX_MOVER BY 1 DO
			control.BasicControl[i].Para.StopDec := 10000000; 	
			control.BasicControl[i].Command.Stop := TRUE;	
		END_FOR
		IF TonAborting.Q THEN
			control.BasicControl[i].Command.Stop := FALSE;	
			TonAborting.IN := FALSE;
			iStoppingSequence := 30;
		END_IF
		
	30:
		FOR i:= 1 TO config.MAX_MOVER BY 1 DO	
			control.BasicControl[i].Command.Power := FALSE;	
		END_FOR
		iStoppingSequence := 40;
		
	40:
		;
		
END_CASE
TonAborting(PT := T#500MS);
