// PATH: _root/Device/Plc Logic/Application/POUs/010AxisBase/FTSCalcAbsoluteFromModulo
// === DECLARATION ===
FUNCTION FTSCalcAbsoluteFromModulo : LREAL
VAR_INPUT
	targer_pos: LREAL;
	dirertion: LREAL;
	period_Pos: lreal;
END_VAR
VAR_IN_OUT
	stAxis: ST_Axis;
END_VAR
VAR
	dCurrModTurns: DINT;
	dTestCurrentPos: LREAL;
	dCurrModPos: LREAL;
	dFwdCmdPosition: LREAL;
	dRevCmdPosition: LREAL;
	dRevModTargPos: LREAL;
	dWindowToUse: LREAL;
END_VAR

// === IMPLEMENTATION ===
IF period_Pos > 0 THEN;
	dCurrModPos := stAxis.stNcTOPLC.fModuloSetPos;  
	dCurrModTurns := stAxis.stNcTOPLC.nModuloSetTurns;  
END_IF
dWindowToUse := 1;
IF dCurrModPos > (targer_pos - dWindowToUse) AND dCurrModPos < (targer_pos + dWindowToUse) THEN // in the position window, simply adjust 
	dFwdCmdPosition 						:= targer_pos + (dCurrModTurns)*period_Pos; // go to the current commanded position 
ELSIF targer_pos > dCurrModPos THEN 
	dFwdCmdPosition						:= targer_pos + dCurrModTurns*period_Pos; 
ELSE // position behind us, must add a rev 
	dFwdCmdPosition 						:= targer_pos + (dCurrModTurns+1)*period_Pos; 
END_IF
//calc backword
IF dCurrModPos > (targer_pos - dWindowToUse) AND dCurrModPos  < (targer_pos + dWindowToUse) THEN // subtract a rev and go
	dRevCmdPosition 						:= (dCurrModTurns - 1)* period_Pos + targer_pos;
ELSIF dCurrModPos > targer_pos  THEN 
	dRevCmdPosition 						:= targer_pos + (dCurrModTurns * period_Pos);
ELSE // have to go through a rev to get there
	dRevCmdPosition 						:= (dCurrModTurns - 1)* period_Pos + targer_pos;                                   		
END_IF

IF dirertion = 1 THEN 
	FTSCalcAbsoluteFromModulo 				:= dFwdCmdPosition ;	
ELSIF dirertion = 3 THEN 
	FTSCalcAbsoluteFromModulo				:= dRevCmdPosition; 
ELSIF dirertion = 2 THEN 
	IF stAxis.stNcTOPLC.fSetPos - dRevCmdPosition < dFwdCmdPosition - stAxis.stNcTOPLC.fSetPos THEN // go backwards  
		FTSCalcAbsoluteFromModulo			:= dRevCmdPosition; 
	ELSE // go forwards  
		FTSCalcAbsoluteFromModulo			:= dFwdCmdPosition; 
	END_IF 
ELSE // current direction not implemented 
	FTSCalcAbsoluteFromModulo 				:= stAxis.stNcTOPLC.fSetPos; // go where you are 
END_IF
