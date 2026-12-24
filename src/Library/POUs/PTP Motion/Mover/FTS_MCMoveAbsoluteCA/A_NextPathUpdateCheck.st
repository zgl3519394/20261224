// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Mover/FTS_MCMoveAbsoluteCA/A_NextPathUpdateCheck
// === IMPLEMENTATION ===
IF (_pNextRoadmover^.stPLCTONC.nRoadID_1<>0)THEN  //跨路段指令
		IF(_pNextRoadmover^.stAxisStatus.nNcCycleCounter=0)THEN
			IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
				IF (_eNextRoadDirection=E_Direction.DIRECTION_POSITIVE)THEN 
					_fNeRoadMoverPos:=_fCuRoadLength +_pNextRoadmover^.stNcTOPLC.fActPos-_pNextRoadmover^.stAxisParam.fClampLength*0.5-_fGap;
				ELSE
					_fNeRoadMoverPos:=_fCuRoadLength +_fNextRoadLength-(_pNextRoadmover^.stNcTOPLC.fActPos+_pNextRoadmover^.stAxisParam.fClampLength*0.5+_fGap);	
				END_IF
				_fDyPathDis1:= _fNeRoadMoverPos-stAxis.stPLCTONC.stEndPosition.fPosition;
						
			ELSE
				IF (_eNextRoadDirection=E_Direction.DIRECTION_POSITIVE)THEN 
					_fNeRoadMoverPos:=_pNextRoadmover^.stNcTOPLC.fActPos-_pNextRoadmover^.stAxisParam.fClampLength*0.5-_fGap;
				ELSE
					_fNeRoadMoverPos:=_fNextRoadLength-(_pNextRoadmover^.stNcTOPLC.fActPos+_pNextRoadmover^.stAxisParam.fClampLength*0.5+_fGap);
				END_IF
				_fDyPathDis1:= stAxis.stPLCTONC.stEndPosition.fPosition+_fNeRoadMoverPos;			
			END_IF 	
		ELSE
		  IF (_pNextRoadmover^.stPLCTONC.stStartPosition.nRoadID=stAxis.stNcTOPLC.nCuRoadID) THEN   //起始路段与当期路段相同
				IF (_pNextRoadmover^.stAxisStatus.stPathRef._nPathSegmentNum=1)THEN 
						IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
							_fNeRoadMoverPos:=_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath[0].fEndPos-_fGap;
							_fDyPathDis1:= _fNeRoadMoverPos-stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos;
						ELSE
							 _fNeRoadMoverPos:=_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath[0].fEndPos+_fGap;
							_fDyPathDis1:=stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos-_fNeRoadMoverPos;				
						END_IF 
				ELSIF (_pNextRoadmover^.stAxisStatus.stPathRef._nPathSegmentNum=2)THEN
						IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
							_fNeRoadMoverPos:=_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath[1].fEndPos-_fGap;
							_fDyPathDis1:= _fNeRoadMoverPos-stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos;
						ELSE
							 _fNeRoadMoverPos:=_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath[1].fEndPos+_fGap;
							_fDyPathDis1:=stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos-_fNeRoadMoverPos;				
						END_IF 
				ELSE
					;
				END_IF
		  ELSE  //起始路段与当期路段不相同
			   IF (_pNextRoadmover^.stAxisStatus.stPathRef._nPathSegmentNum=1)THEN 
						IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
							IF (_eNextRoadDirection=E_Direction.DIRECTION_POSITIVE)THEN 
								_fNeRoadMoverPos:=_fCuRoadLength+(_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath[0].fEndPos-_fGap);
							ELSE
								_fNeRoadMoverPos:=_fCuRoadLength+_fNextRoadLength-(_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath[0].fEndPos+_fGap);
							END_IF
							_fDyPathDis1:= _fNeRoadMoverPos-stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos;
						ELSE
							IF (_eNextRoadDirection=E_Direction.DIRECTION_POSITIVE)THEN 
								_fNeRoadMoverPos:=_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath[0].fEndPos-_fGap;
							ELSE
								_fNeRoadMoverPos:=_fNextRoadLength-(_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath[0].fEndPos+_fGap);
							END_IF
							_fDyPathDis1:=stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos+_fNeRoadMoverPos;				
						END_IF 
				ELSIF (_pNextRoadmover^.stAxisStatus.stPathRef._nPathSegmentNum=2)THEN
					
						IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
							IF (_eNextRoadDirection=E_Direction.DIRECTION_POSITIVE)THEN 
								_fNeRoadMoverPos:=_fCuRoadLength+(_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath[1].fEndPos-_fGap);
							ELSE
								_fNeRoadMoverPos:=_fCuRoadLength+_fNextRoadLength-(_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath[1].fEndPos+_fGap);
							END_IF
							_fDyPathDis1:= _fNeRoadMoverPos-stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos;
						ELSE
							IF (_eNextRoadDirection=E_Direction.DIRECTION_POSITIVE)THEN 
								_fNeRoadMoverPos:=_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath[1].fEndPos-_fGap;
							ELSE
								_fNeRoadMoverPos:=_fNextRoadLength-(_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath[1].fEndPos+_fGap);
							 END_IF
							_fDyPathDis1:=stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos+_fNeRoadMoverPos;				
						END_IF 
				ELSE
					;
				END_IF
		   END_IF
		END_IF
ELSE   //非跨路段指令
	IF(_pNextRoadmover^.stAxisStatus.nNcCycleCounter=0)THEN
			IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
				IF (_eNextRoadDirection=E_Direction.DIRECTION_POSITIVE)THEN 
					_fNeRoadMoverPos:=_fCuRoadLength +_pNextRoadmover^.stNcTOPLC.fActPos-_pNextRoadmover^.stAxisParam.fClampLength*0.5-_fGap;
				ELSE
					_fNeRoadMoverPos:=_fCuRoadLength +_fNextRoadLength-(_pNextRoadmover^.stNcTOPLC.fActPos+_pNextRoadmover^.stAxisParam.fClampLength*0.5+_fGap);	
				END_IF
				_fDyPathDis1:= _fNeRoadMoverPos-stAxis.stPLCTONC.stEndPosition.fPosition;
						
			ELSE
				IF (_eNextRoadDirection=E_Direction.DIRECTION_POSITIVE)THEN 
					_fNeRoadMoverPos:=_pNextRoadmover^.stNcTOPLC.fActPos-_pNextRoadmover^.stAxisParam.fClampLength*0.5-_fGap;
				ELSE
					_fNeRoadMoverPos:=_fNextRoadLength-(_pNextRoadmover^.stNcTOPLC.fActPos+_pNextRoadmover^.stAxisParam.fClampLength*0.5+_fGap);
				END_IF
				_fDyPathDis1:= stAxis.stPLCTONC.stEndPosition.fPosition+_fNeRoadMoverPos;			
			END_IF 	
	ELSE
			IF (_pNextRoadmover^.stAxisStatus.stPathRef._nPathSegmentNum=1)THEN 
					IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
						IF (_eNextRoadDirection=E_Direction.DIRECTION_POSITIVE)THEN 
							_fNeRoadMoverPos:=_fCuRoadLength+(_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath[0].fEndPos-_fGap);
						ELSE
							_fNeRoadMoverPos:=_fCuRoadLength+_fNextRoadLength-(_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath[0].fEndPos+_fGap);
						END_IF
						_fDyPathDis1:= _fNeRoadMoverPos-stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos;
					ELSE
						IF (_eNextRoadDirection=E_Direction.DIRECTION_POSITIVE)THEN 
							_fNeRoadMoverPos:=_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath[0].fEndPos-_fGap;
						ELSE
							_fNeRoadMoverPos:=_fNextRoadLength-(_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath[0].fEndPos+_fGap);
						 END_IF
						_fDyPathDis1:=stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos+_fNeRoadMoverPos;				
					END_IF 
			ELSIF (_pNextRoadmover^.stAxisStatus.stPathRef._nPathSegmentNum=2)THEN
				
					IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
						IF (_eNextRoadDirection=E_Direction.DIRECTION_POSITIVE)THEN 
							_fNeRoadMoverPos:=_fCuRoadLength+(_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath[1].fEndPos-_fGap);
						ELSE
							_fNeRoadMoverPos:=_fCuRoadLength+_fNextRoadLength-(_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath[1].fEndPos+_fGap);
						END_IF
						_fDyPathDis1:= _fNeRoadMoverPos-stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos;
					ELSE
						IF (_eNextRoadDirection=E_Direction.DIRECTION_POSITIVE)THEN 
							_fNeRoadMoverPos:=_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath[1].fEndPos-_fGap;
						ELSE
							_fNeRoadMoverPos:=_fNextRoadLength-(_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath[1].fEndPos+_fGap);
						 END_IF
						_fDyPathDis1:=stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos+_fNeRoadMoverPos;				
					END_IF 
			ELSE
				;
			END_IF
	END_IF

END_IF


IF (stAxis.stAxisStatus.stPathRef._nPathSegmentNum=1)THEN 
   _fStartTime:=stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fTotalTime-stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fTd-_fCurrentTime;
  
ELSIF (stAxis.stAxisStatus.stPathRef._nPathSegmentNum=2)THEN 
	_fStartTime:=stAxis.stAxisStatus.stPathRef.aExecutablePath[1].fTotalTime-stAxis.stAxisStatus.stPathRef.aExecutablePath[1].fTd-_fCurrentTime;
ELSE
	;
END_IF
