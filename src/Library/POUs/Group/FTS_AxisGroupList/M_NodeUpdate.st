// PATH: _root/Device/Plc Logic/Application/Library/POUs/Group/FTS_AxisGroupList/M_NodeUpdate
// === DECLARATION ===
METHOD M_NodeUpdate : BOOL
VAR_IN_OUT
	aRoadRef: ARRAY[1..GVl_MC.cRoadNum] OF ST_RoadRef;
	aAxis: ARRAY[1..GVl_MC.MAX_MOVER] OF ST_Axis;
END_VAR
VAR
	_nIndex: UINT;
	_nSubIndex: UINT;
END_VAR

// === IMPLEMENTATION ===
_bSameCount:=FALSE;
FOR _nIndex:=1 TO GVl_MC.cRoadNum  DO
	 IF(_aRoadCount[_nIndex]<>aRoadRef[_nIndex].nMoverCounter)THEN 
		  _bSameCount:=FALSE;
		  EXIT;
	 ELSE
		 _bSameCount:=TRUE;
		 
	 END_IF
	 //_aRoadCount[_nIndex]:=aRoadRef[_nIndex].nMoverCounter;
END_FOR
IF _bSameCount THEN 
	RETURN;
END_IF
FOR _nIndex:=1 TO GVl_MC.cRoadNum  DO
	 
	 _aRoadCount[_nIndex]:=aRoadRef[_nIndex].nMoverCounter;
END_FOR


FOR _nIndex:=1 TO GVl_MC.cRoadNum  DO
	
	 IF (aRoadRef[_nIndex].nMoverCounter<>0)THEN 
		 FOR _nSubIndex:=1 TO GVL_MC.MAX_MOVER  DO
		     IF (aRoadRef[_nIndex].aNode[_nSubIndex].nAxisId<>0)THEN 
				 aAxis[DWORD_TO_UINT(aRoadRef[_nIndex].aNode[_nSubIndex].nAxisId)].stAxisStatus.pPremover:=aRoadRef[_nIndex].aNode[_nSubIndex].pPremover;
				 aAxis[DWORD_TO_UINT(aRoadRef[_nIndex].aNode[_nSubIndex].nAxisId)].stAxisStatus.pAftermover:=aRoadRef[_nIndex].aNode[_nSubIndex].pAftermover;
			 
			 END_IF
		 END_FOR 
		 
	 END_IF
	
END_FOR
