// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Standard/FTS_MCMoveAbsolute_Std/A_ParamCheck
// === IMPLEMENTATION ===

A_MeasureIn();

IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
	IF (fPosition<stAxis.stNcTOPLC.fActPos)THEN
		 _bParamError:=TRUE;
		 nErrorID:=30078;
		 RETURN;
	END_IF
ELSE
	IF (fPosition>stAxis.stNcTOPLC.fActPos)THEN
		 _bParamError:=TRUE;
		  nErrorID:=30079;
		 RETURN;
	END_IF
END_IF

IF (fPosition<>0) AND (fVelocity=0) THEN       // param error 
	 _bParamError:=TRUE;
	 nErrorID:=30080;
	 RETURN;
END_IF
