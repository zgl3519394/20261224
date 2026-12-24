// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Standard/FTS_MCMoveAdditive_Std/A_ParamCheck
// === IMPLEMENTATION ===
A_MeasureIn();

IF (fDistance<>0) AND (fVelocity=0) THEN       // param error 
			
	_bParamError:=TRUE;		
	nErrorID:=30098;
	RETURN;
END_IF
