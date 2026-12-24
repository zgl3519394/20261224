// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/WSC/EXECUTE
// === DECLARATION ===
METHOD EXECUTE : BOOL
VAR_INPUT
END_VAR

// === IMPLEMENTATION ===
CASE CurrentMode OF
    2:
	IF IsReadyToAutoRun THEN
		FOR i:=1 TO config.MAX_STATION BY 1 DO
	IF SC_FTS.STA_FTS[i].cmdStop THEN
		fbQueue[i].EnableGetMover := FALSE;
		fbStation[i].EnableGetMover := FALSE;
		SC_FTS.STA_FTS[i].cmdStart := FALSE;
		SC_FTS.STA_FTS[i].cmdAbort := FALSE;
		IF fbStation[i].M_Stop() AND fbQueue[i].M_Stop() THEN
			SC_FTS.STA_FTS[i].stateCurrent := eStationState.STOPPED;
		ELSE
			SC_FTS.STA_FTS[i].stateCurrent := eStationState.STOPPING;
		END_IF
	END_IF
	
	IF SC_FTS.STA_FTS[i].cmdAbort THEN
		fbQueue[i].EnableGetMover := FALSE;
		fbStation[i].EnableGetMover := FALSE;
		IF fbStation[i].M_Halt() AND fbQueue[i].M_Halt() THEN
			SC_FTS.STA_FTS[i].stateCurrent := eStationState.ABORTED;
		ELSE
			SC_FTS.STA_FTS[i].stateCurrent := eStationState.ABORTING;
		END_IF
	ELSIF SC_FTS.STA_FTS[i].cmdStart THEN
		fbQueue[i].EnableGetMover := TRUE;
		


		fbQueue[i].M_Execute();
		fbStation[i].EnableGetMover := TRUE;
		fbStation[i].M_Execute();
		SC_FTS.STA_FTS[i].stateCurrent := eStationState.EXECUTE;
	END_IF
	
	IF SC_FTS.STA_FTS[i].cmdReset AND NOT SC_FTS.STA_FTS[i].cmdStop THEN
		IF fbStation[i].M_Resetting() AND fbQueue[i].M_Resetting() THEN
			SC_FTS.STA_FTS[i].stateCurrent := eStationState.IDLE;
		ELSE
			SC_FTS.STA_FTS[i].stateCurrent := eStationState.RESETTING;
		END_IF
	END_IF
END_FOR


	;
	END_IF
END_CASE
