// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Mover/FTS_MCMoveAbsoluteCA/A_PathUpdateCheck
// === IMPLEMENTATION ===
IF (_pPremover^.stNcTOPLC.nAxisId<>0)THEN
	IF(_pPremover^.stAxisStatus.nNcCycleCounter=0)THEN  //静止
		IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
			_fDyPathDis1:= _pPremover^.stNcTOPLC.fActPos-stAxis.stPLCTONC.stEndPosition.fPosition-_pPremover^.stAxisParam.fClampLength*0.5-_fGap;
			IF _bIsGroupMember THEN  //03.31 
				_fDyPathDis1:= _pPremover^.stNcTOPLC.fActPos-stAxis.stPLCTONC.stEndPosition.fPosition-_fGroupInGap;
			END_IF
			IF (_pPremover^.stNcTOPLC.fActPos<stAxis.stNcTOPLC.fActPos)AND(_nSysType=3)THEN
				_fDyPathDis1:= _pPremover^.stNcTOPLC.fActPos+stAxis.stNcTOPLC.fModuloFactor-stAxis.stPLCTONC.stEndPosition.fPosition-_pPremover^.stAxisParam.fClampLength*0.5-_fGap;
				IF _bIsGroupMember THEN  //03.31 
					_fDyPathDis1:= _pPremover^.stNcTOPLC.fActPos+stAxis.stNcTOPLC.fModuloFactor-stAxis.stPLCTONC.stEndPosition.fPosition-_fGroupInGap;
				END_IF
			END_IF
			
		ELSE
			//_fDyPathDis1:= stAxis.stPLCTONC.stEndPosition.fPosition-_pPremover^.stNcTOPLC.fActPos+_pPremover^.stAxisParam.fGap+_pPremover^.stAxisParam.fClampLength*0.5+_fClampLength;
			_fDyPathDis1:= stAxis.stPLCTONC.stEndPosition.fPosition-_pPremover^.stNcTOPLC.fActPos-_pPremover^.stAxisParam.fClampLength*0.5-_fGap;
			IF _bIsGroupMember THEN  //03.31 
				_fDyPathDis1:=stAxis.stPLCTONC.stEndPosition.fPosition- _pPremover^.stNcTOPLC.fActPos-_fGroupInGap;
			END_IF
			IF (_pPremover^.stNcTOPLC.fActPos>stAxis.stNcTOPLC.fActPos)AND(_nSysType=3)THEN
				_fDyPathDis1:= stAxis.stPLCTONC.stEndPosition.fPosition+stAxis.stNcTOPLC.fModuloFactor-_pPremover^.stNcTOPLC.fActPos-_pPremover^.stAxisParam.fClampLength*0.5-_fGap;
				IF _bIsGroupMember THEN  //03.31 
					_fDyPathDis1:= stAxis.stPLCTONC.stEndPosition.fPosition+stAxis.stNcTOPLC.fModuloFactor-_pPremover^.stNcTOPLC.fActPos-_fGroupInGap;
				END_IF
			END_IF
		END_IF 
	ELSE
		// 04.15 增加运动方向判断
		IF (eDirection=E_Direction.DIRECTION_POSITIVE)AND _pPremover^.stAxisStatus.bNegativeDirection THEN
			RETURN;
		END_IF
		IF (eDirection=E_Direction.DIRECTION_NEGATIVE)AND _pPremover^.stAxisStatus.bPositiveDirection THEN
			RETURN;
		END_IF
		// 04.15 增加运动方向判断
		IF (_pPremover^.stAxisStatus.stPathRef._nPathSegmentNum=1)THEN 
			IF (stAxis.stAxisStatus.stPathRef._nPathSegmentNum=1)THEN 
				IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
					//_fDyPathDis1:= _pPremover^.stAxisStatus.stPathRef.aSafePath[0].fEndPos-stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos-_fClampLength;
					_fDyPathDis1:= _pPremover^.stAxisStatus.stPathRef.aSafePath[0].fEndPos-stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos-_fGap;
					IF _bIsGroupMember THEN  //03.31 
						_fDyPathDis1:= _pPremover^.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos-stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos-_fGroupInGap;
					END_IF
					IF (_pPremover^.stNcTOPLC.fActPos<stAxis.stNcTOPLC.fActPos)AND(_nSysType=3)THEN
						_fDyPathDis1:= _pPremover^.stAxisStatus.stPathRef.aSafePath[0].fEndPos+stAxis.stNcTOPLC.fModuloFactor-stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos-_fGap;
						IF _bIsGroupMember THEN  //03.31
							_fDyPathDis1:=_pPremover^.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos+stAxis.stNcTOPLC.fModuloFactor-stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos-_fGroupInGap;
						END_IF
					END_IF
				ELSE
					//_fDyPathDis1:= _pPremover^.stAxisStatus.stPathRef.aSafePath[0].fEndPos-stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos+_fClampLength;
					_fDyPathDis1:=stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos-_pPremover^.stAxisStatus.stPathRef.aSafePath[0].fEndPos-_fGap;
					IF _bIsGroupMember THEN  //03.31 
						_fDyPathDis1:= stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos-_pPremover^.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos-_fGroupInGap;
					END_IF
					IF (_pPremover^.stNcTOPLC.fActPos>stAxis.stNcTOPLC.fActPos)AND(_nSysType=3)THEN
						_fDyPathDis1:=stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos+stAxis.stNcTOPLC.fModuloFactor-_pPremover^.stAxisStatus.stPathRef.aSafePath[0].fEndPos-_fGap;
						IF _bIsGroupMember THEN  //03.31
							_fDyPathDis1:=stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos+stAxis.stNcTOPLC.fModuloFactor-_pPremover^.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos-_fGroupInGap;
						END_IF
					END_IF
				END_IF 
			ELSIF(stAxis.stAxisStatus.stPathRef._nPathSegmentNum=2)THEN 
				IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
					//_fDyPathDis1:= _pPremover^.stAxisStatus.stPathRef.aSafePath[0].fEndPos-stAxis.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos-_fClampLength;
					_fDyPathDis1:= _pPremover^.stAxisStatus.stPathRef.aSafePath[0].fEndPos-stAxis.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos-_fGap;
					IF _bIsGroupMember THEN  //03.31 
						_fDyPathDis1:= _pPremover^.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos-stAxis.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos-_fGroupInGap;
					END_IF
					IF (_pPremover^.stNcTOPLC.fActPos<stAxis.stNcTOPLC.fActPos)AND(_nSysType=3)THEN
						_fDyPathDis1:= _pPremover^.stAxisStatus.stPathRef.aSafePath[0].fEndPos+stAxis.stNcTOPLC.fModuloFactor-stAxis.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos-_fGap;
						IF _bIsGroupMember THEN  //03.31
							_fDyPathDis1:=_pPremover^.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos+stAxis.stNcTOPLC.fModuloFactor-stAxis.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos-_fGroupInGap;
						END_IF
					END_IF
				ELSE
					//_fDyPathDis1:= _pPremover^.stAxisStatus.stPathRef.aSafePath[0].fEndPos-stAxis.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos+_fClampLength;
					_fDyPathDis1:= stAxis.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos-_pPremover^.stAxisStatus.stPathRef.aSafePath[0].fEndPos-_fGap;
					IF _bIsGroupMember THEN  //03.31 
						_fDyPathDis1:= stAxis.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos-_pPremover^.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos-_fGroupInGap;
					END_IF
					IF (_pPremover^.stNcTOPLC.fActPos>stAxis.stNcTOPLC.fActPos)AND(_nSysType=3)THEN
						_fDyPathDis1:= stAxis.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos+stAxis.stNcTOPLC.fModuloFactor-_pPremover^.stAxisStatus.stPathRef.aSafePath[0].fEndPos-_fGap;
						IF _bIsGroupMember THEN  //03.31
							_fDyPathDis1:=stAxis.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos+stAxis.stNcTOPLC.fModuloFactor-_pPremover^.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos-_fGroupInGap;
						END_IF
					END_IF
				END_IF
			
			ELSE
				;
			
			END_IF
		ELSIF (_pPremover^.stAxisStatus.stPathRef._nPathSegmentNum=2)THEN
			IF (stAxis.stAxisStatus.stPathRef._nPathSegmentNum=1)THEN 
				IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
					
					_fDyPathDis1:= _pPremover^.stAxisStatus.stPathRef.aSafePath[1].fEndPos-stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos-_fGap;
					IF _bIsGroupMember THEN  //03.31 
						_fDyPathDis1:= _pPremover^.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos-stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos-_fGroupInGap;
					END_IF
					IF (_pPremover^.stNcTOPLC.fActPos<stAxis.stNcTOPLC.fActPos)AND(_nSysType=3)THEN
						_fDyPathDis1:= _pPremover^.stAxisStatus.stPathRef.aSafePath[1].fEndPos+stAxis.stNcTOPLC.fModuloFactor-stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos-_fGap;
						IF _bIsGroupMember THEN  //03.31
							_fDyPathDis1:=_pPremover^.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos+stAxis.stNcTOPLC.fModuloFactor-stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos-_fGroupInGap;
						END_IF
					END_IF
				ELSE
					
					_fDyPathDis1:=stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos-_pPremover^.stAxisStatus.stPathRef.aSafePath[1].fEndPos-_fGap;
					IF _bIsGroupMember THEN  //03.31 
						_fDyPathDis1:= stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos-_pPremover^.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos-_fGroupInGap;
					END_IF
					IF (_pPremover^.stNcTOPLC.fActPos>stAxis.stNcTOPLC.fActPos)AND(_nSysType=3)THEN
						_fDyPathDis1:=stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos+stAxis.stNcTOPLC.fModuloFactor-_pPremover^.stAxisStatus.stPathRef.aSafePath[1].fEndPos-_fGap;
						IF _bIsGroupMember THEN  //03.31
							_fDyPathDis1:=stAxis.stAxisStatus.stPathRef.aExecutablePath[0].fEndPos+stAxis.stNcTOPLC.fModuloFactor-_pPremover^.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos-_fGroupInGap;
						END_IF
					END_IF
				END_IF 
			ELSIF(stAxis.stAxisStatus.stPathRef._nPathSegmentNum=2)THEN 
				IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
					
					_fDyPathDis1:= _pPremover^.stAxisStatus.stPathRef.aSafePath[1].fEndPos-stAxis.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos-_fGap;
					IF _bIsGroupMember THEN  //03.31 
						_fDyPathDis1:= _pPremover^.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos-stAxis.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos-_fGroupInGap;
					END_IF
					IF (_pPremover^.stNcTOPLC.fActPos<stAxis.stNcTOPLC.fActPos)AND(_nSysType=3)THEN
						_fDyPathDis1:= _pPremover^.stAxisStatus.stPathRef.aSafePath[1].fEndPos+stAxis.stNcTOPLC.fModuloFactor-stAxis.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos-_fGap;
						IF _bIsGroupMember THEN  //03.31
							_fDyPathDis1:=_pPremover^.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos+stAxis.stNcTOPLC.fModuloFactor-stAxis.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos-_fGroupInGap;
						END_IF
					END_IF
				ELSE
					
					_fDyPathDis1:= stAxis.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos-_pPremover^.stAxisStatus.stPathRef.aSafePath[1].fEndPos-_fGap;
					IF _bIsGroupMember THEN  //03.31 
						_fDyPathDis1:= stAxis.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos-_pPremover^.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos-_fGroupInGap;
					END_IF
					IF (_pPremover^.stNcTOPLC.fActPos>stAxis.stNcTOPLC.fActPos)AND(_nSysType=3)THEN
						_fDyPathDis1:= stAxis.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos+stAxis.stNcTOPLC.fModuloFactor-_pPremover^.stAxisStatus.stPathRef.aSafePath[1].fEndPos-_fGap;
						IF _bIsGroupMember THEN  //03.31
							_fDyPathDis1:=stAxis.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos+stAxis.stNcTOPLC.fModuloFactor-_pPremover^.stAxisStatus.stPathRef.aExecutablePath[1].fEndPos-_fGroupInGap;
						END_IF
					END_IF
				END_IF
			
			ELSE
				;
			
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
