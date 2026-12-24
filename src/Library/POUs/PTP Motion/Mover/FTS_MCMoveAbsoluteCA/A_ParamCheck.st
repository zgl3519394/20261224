// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Mover/FTS_MCMoveAbsoluteCA/A_ParamCheck
// === IMPLEMENTATION ===
A_MeasureIn();

(*IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
	IF (fPosition<stAxis.stNcTOPLC.fActPos)THEN
		 _bParamError:=TRUE;
		 nErrorID:=29678;
		 RETURN;
	END_IF
ELSE
	IF (fPosition>stAxis.stNcTOPLC.fActPos)THEN
		 _bParamError:=TRUE;
		  nErrorID:=29679;
		 RETURN;
	END_IF
END_IF*)
IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
	//IF (fPosition<stAxis.stNcTOPLC.fActPos)THEN  //04.29
	IF (fPosition<(stAxis.stNcTOPLC.fActPos-1))THEN  //04.29
		 _bParamError:=TRUE;
		 nErrorID:=29678;
		 RETURN;
	END_IF
ELSE
	//IF (fPosition>stAxis.stNcTOPLC.fActPos)THEN   //04.29
	IF (fPosition>(stAxis.stNcTOPLC.fActPos+1))THEN   //04.29 计算误差
		 _bParamError:=TRUE;
		  nErrorID:=29679;
		 RETURN;
	END_IF
END_IF
IF (fPosition<>0) AND (fVelocity=0) THEN       // param error 
	 _bParamError:=TRUE;
	 nErrorID:=29680;
	 RETURN;
END_IF

///04.20  增加roaid 判断
IF (_pPremover^.stNcTOPLC.nAxisId<>0)  THEN
	IF stAxis.stNcTOPLC.nCuRoadID<>_pPremover^.stNcTOPLC.nCuRoadID THEN 
		 _bParamError:=TRUE;
	      nErrorID:=29682;
	     RETURN;
	END_IF
END_IF

IF(_pNextRoadmover^.stNcTOPLC.nAxisId<>0)THEN
	IF stAxis.stNcTOPLC.nCuRoadID=_pNextRoadmover^.stNcTOPLC.nCuRoadID THEN 
		 _bParamError:=TRUE;
	      nErrorID:=29683;
	     RETURN;
	END_IF
END_IF
