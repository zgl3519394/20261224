// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Standard/FTS_MCMoveVelocity_Std/A_ParamCheck
// === IMPLEMENTATION ===

A_MeasureIn();

IF (fVelocity=0) THEN       // param error 
		_bParamError:=TRUE;
		nErrorID:=30108;
		return;
 END_IF
