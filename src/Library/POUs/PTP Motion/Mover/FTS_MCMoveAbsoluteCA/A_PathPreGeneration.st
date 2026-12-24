// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Mover/FTS_MCMoveAbsoluteCA/A_PathPreGeneration
// === IMPLEMENTATION ===
_fLastParam_Pos:=fPosition;
_fLastParam_Vel:=fVelocity;

_fLastVelocity:=stAxis.stAxisStatus.stPathRef.fTargetVelocity;

stAxis.stPLCTONC.stStartPosition.fPosition:=stAxis.stNcTOPLC.fActPos;
stAxis.stPLCTONC.stStartPosition.fVelocity:=stAxis.stNcTOPLC.fActVelo;
stAxis.stPLCTONC.stStartPosition.fAccleration:=_fAcc;
stAxis.stPLCTONC.stStartPosition.fDeceleration:=_fDec;
stAxis.stPLCTONC.stStartPosition.fbJerk:=fJerk;
stAxis.stPLCTONC.stStartPosition.nRoadID:=stAxis.stNcTOPLC.nCuRoadID;   //02.20


stAxis.stPLCTONC.fTargetVelocity:=_fSetVelo;
stAxis.stPLCTONC.fSetVelocity:=_fSetVelo;  //04.25
stAxis.stPLCTONC.fTargetPos:=fPosition;   //03.20
stAxis.stPLCTONC.stEndPosition.fVelocity:=0;
stAxis.stPLCTONC.stEndPosition.fAccleration:=_fAcc;
stAxis.stPLCTONC.stEndPosition.fDeceleration:=_fDec;
stAxis.stPLCTONC.stEndPosition.fbJerk:=fJerk;
stAxis.stPLCTONC.stEndPosition.nRoadID:=stAxis.stNcTOPLC.nCuRoadID;   //02.20

stAxis.stPLCTONC.nSysType:=_nSysType;
IF (_nSysType=1)OR (_nSysType=4) THEN 
	stAxis.stPLCTONC.nSysType:=2;
END_IF

stAxis.stAxisStatus.stPathRef.fGap:=_fClampLength;
stAxis.stAxisStatus.stPathRef.fSetGap:=_fGap;


stAxis.stPLCTONC.fRoad1_Length:=_fCuRoadLength;  //05.24
stAxis.stPLCTONC.fRoad2_Length:=_fNextRoadLength; // 05.24
// 是否成组判断，并根据条件计算组内gap距离  03.31
IF (_pPremover^.stNcTOPLC.nAxisId<>0)  THEN 
	IF (_pPremover^.stAxisStatus.stGroupRef.eGroupType<>E_GroupType.GROUPTYPE_NONE)
           AND (stAxis.stAxisStatus.stGroupRef.eGroupType<>E_GroupType.GROUPTYPE_NONE)THEN 
		IF (_pPremover^.stAxisStatus.stGroupRef.nGroupId=stAxis.stAxisStatus.stGroupRef.nGroupId)THEN
            IF NOT _bIsGroupMember THEN
			    _fGroupInGap:=FTS_LTrunc(ABS(_pPremover^.stNcTOPLC.fActPos-stAxis.stNcTOPLC.fActPos));
			    
			END_IF
			//stAxis.stAxisStatus.stPathRef.fGroupInGap:=_fGroupInGap;
			stAxis.stPLCTONC.fGroupInGap:=_fGroupInGap;
			_bIsGroupMember:=TRUE;
		END_IF
	ELSE
		_bIsGroupMember:=FALSE;
	END_IF
ELSE
	_bIsGroupMember:=FALSE;
END_IF
// 判断如果成组，实际位置超过规划位置，按实际物理位置作为起点规划路径
IF _bIsGroupMember THEN 
	IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
        IF (stAxis.stNcTOPLC.fModuloSetPos<stAxis.stCodToNCParam.fActualPos)THEN 
			stAxis.stPLCTONC.stStartPosition.fPosition:=stAxis.stNcTOPLC.fActPos;
		END_IF
	ELSE
		IF (stAxis.stNcTOPLC.fModuloSetPos<stAxis.stCodToNCParam.fActualPos)THEN 
			stAxis.stPLCTONC.stStartPosition.fPosition:=stAxis.stNcTOPLC.fActPos;
		END_IF
    END_IF
END_IF


(******************save premover path ***************)
IF (_pPremover^.stNcTOPLC.nAxisId<>0)AND NOT bCollsionNotValid THEN
	
	IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
		
		(*_fPrePosition:=FC_FindPosition(pPathData:=_pPremover^.stAxisStatus.stPathRef.aSafePath )-_fGap;
		IF (_pPremover^.stNcTOPLC.fActPos<stAxis.stNcTOPLC.fActPos)AND(_nSysType=3)THEN    //cycle positive move
			_fPrePosition:=_fPrePosition+stAxis.stNcTOPLC.fModuloFactor;
		END_IF 
		IF _bIsGroupMember THEN   //03.31  重新计算组内可达位置
			_fPrePosition:=FC_FindPosition(pPathData:=_pPremover^.stAxisStatus.stPathRef.aExecutablePath)-_fGroupInGap;
		END_IF*)  //04.14注释
		IF _pPremover^.stAxisStatus.bPositiveDirection THEN 
			_fPrePosition:=FC_FindPosition(pPathData:=_pPremover^.stAxisStatus.stPathRef.aSafePath )-_fGap;
			IF (_pPremover^.stNcTOPLC.fActPos<stAxis.stNcTOPLC.fActPos)AND(_nSysType=3)THEN    //cycle positive move
				_fPrePosition:=_fPrePosition+stAxis.stNcTOPLC.fModuloFactor;
			END_IF 
			IF _bIsGroupMember THEN   //03.31  重新计算组内可达位置
				_fPrePosition:=FC_FindPosition(pPathData:=_pPremover^.stAxisStatus.stPathRef.aExecutablePath)-_fGroupInGap;
			END_IF
		ELSE
			_fPrePosition:=FC_FindPosition(pPathData:=_pPremover^.stAxisStatus.stPathRef.aExecutablePath)-_pPremover^.stAxisParam.fClampLength*0.5-_fGap;
			IF (_pPremover^.stNcTOPLC.fActPos<stAxis.stNcTOPLC.fActPos)AND(_nSysType=3)THEN    //cycle positive move
				_fPrePosition:=_fPrePosition+stAxis.stNcTOPLC.fModuloFactor;
			END_IF 
			
		END_IF
		_fPrePositionTemp:=_fPrePosition;
    ELSE
		
		(*_fPrePosition:=FC_FindPosition(pPathData:=_pPremover^.stAxisStatus.stPathRef.aSafePath )+_fGap;
		IF (_pPremover^.stNcTOPLC.fActPos>stAxis.stNcTOPLC.fActPos)AND(_nSysType=3)THEN    //cycle negative  move
			_fPrePosition:=_fPrePosition-stAxis.stNcTOPLC.fModuloFactor;
		     
		END_IF
		IF _bIsGroupMember THEN   //03.31  重新计算组内可达位置
			_fPrePosition:=FC_FindPosition(pPathData:=_pPremover^.stAxisStatus.stPathRef.aExecutablePath)+_fGroupInGap;
		END_IF
	    _fPrePositionTemp:=_fPrePosition;*) //04.15注释
		IF _pPremover^.stAxisStatus.bNegativeDirection THEN // 负向
			_fPrePosition:=FC_FindPosition(pPathData:=_pPremover^.stAxisStatus.stPathRef.aSafePath )+_fGap;
			IF (_pPremover^.stNcTOPLC.fActPos>stAxis.stNcTOPLC.fActPos)AND(_nSysType=3)THEN    //cycle negative  move
				_fPrePosition:=_fPrePosition-stAxis.stNcTOPLC.fModuloFactor;
				 
			END_IF
			IF _bIsGroupMember THEN   //03.31  重新计算组内可达位置
				_fPrePosition:=FC_FindPosition(pPathData:=_pPremover^.stAxisStatus.stPathRef.aExecutablePath)+_fGroupInGap;
			END_IF
		ELSE
			_fPrePosition:=FC_FindPosition(pPathData:=_pPremover^.stAxisStatus.stPathRef.aExecutablePath )+_pPremover^.stAxisParam.fClampLength*0.5+_fGap;
			IF (_pPremover^.stNcTOPLC.fActPos>stAxis.stNcTOPLC.fActPos)AND(_nSysType=3)THEN    //cycle negative  move
				_fPrePosition:=_fPrePosition-stAxis.stNcTOPLC.fModuloFactor;
				 
			END_IF
		END_IF
		_fPrePositionTemp:=_fPrePosition;
	END_IF
    
	IF (_pPremover^.stAxisStatus.nNcCycleCounter=0)THEN      //premover is not ready	
		IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
				_fPrePosition:=_pPremover^.stNcTOPLC.fActPos-_pPremover^.stAxisParam.fClampLength*0.5-_fGap;
				IF (_pPremover^.stNcTOPLC.fActPos<stAxis.stNcTOPLC.fActPos)AND(_nSysType=3)THEN 
				    _fPrePosition:=_pPremover^.stNcTOPLC.fActPos+stAxis.stNcTOPLC.fModuloFactor-_pPremover^.stAxisParam.fClampLength*0.5-_fGap;
                END_IF
				IF _bIsGroupMember THEN   //03.31  重新计算组内可达位置
					_fPrePosition:=_pPremover^.stNcTOPLC.fActPos-_fGroupInGap;
				END_IF
				IF (_fPrePosition<=stAxis.stNcTOPLC.fActPos)AND(_fPrePosition<_fSetPos)THEN  //11/26
					
					(*_bSegOver:=TRUE;
					IF (_fLastGap<>fGap)AND (stAxis.stAxisStatus.nNcCycleCounter<>0)THEN    //12.30  增加gap更新校验
						//_bParamError:=TRUE;
						// nErrorID:=29681;
						_bNegPosStop:=TRUE;
						_fLastGap:=fGap;
					END_IF
					RETURN; *)  //04.0注释
					IF NOT _bIsGroupMember THEN   //04.02 
						_bSegOver:=TRUE;
						IF (_fLastGap<>fGap)AND (stAxis.stAxisStatus.nNcCycleCounter<>0)THEN    //12.30  增加gap更新校验
							_bNegPosStop:=TRUE;
							_fLastGap:=fGap;
						END_IF
						RETURN; 
					ELSE
						IF _pPremover^.stPLCTONC.bEndPosCalDone AND(stAxis.stAxisStatus.nNcCycleCounter=0)THEN 
							IF _fSetPos>(_pPremover^.stPLCTONC.stEndPosition.fPosition-_fGroupInGap) THEN 
								 _fPrePosition:=_pPremover^.stPLCTONC.stEndPosition.fPosition-_fGroupInGap;
							ELSE
								_fPrePosition:=_fSetPos;
							END_IF
						ELSE
	                        _bSegOver:=TRUE;
							IF (_fLastGap<>fGap)AND (stAxis.stAxisStatus.nNcCycleCounter<>0)THEN    //12.30  增加gap更新校验
								_bNegPosStop:=TRUE;
								_fLastGap:=fGap;
							END_IF
							RETURN;
						END_IF
					END_IF
				END_IF
		ELSE
				_fPrePosition:=_pPremover^.stNcTOPLC.fActPos+_pPremover^.stAxisParam.fClampLength*0.5+_fGap;
				IF (_pPremover^.stNcTOPLC.fActPos>stAxis.stNcTOPLC.fActPos)AND(_nSysType=3)THEN    //cycle negative  move 
					_fPrePosition:=_pPremover^.stNcTOPLC.fActPos-stAxis.stNcTOPLC.fModuloFactor+_pPremover^.stAxisParam.fClampLength*0.5+_fGap;
				END_IF
			    IF _bIsGroupMember THEN   //03.31  重新计算组内可达位置
					_fPrePosition:=_pPremover^.stNcTOPLC.fActPos+_fGroupInGap;
				END_IF
			//IF (_fPrePosition>=stAxis.stNcTOPLC.fActPos)THEN  //11.26
				IF (_fPrePosition>=stAxis.stNcTOPLC.fActPos)AND (_fPrePosition>_fSetPos) THEN //11.26
					(*_bSegOver:=TRUE;
					IF (_fLastGap<>fGap)AND (stAxis.stAxisStatus.nNcCycleCounter<>0)THEN    //12.30  增加gap更新校验
						//_bParamError:=TRUE;
						// nErrorID:=29681;
						 _bNegPosStop:=TRUE;
						_fLastGap:=fGap;
					END_IF
					RETURN;*) //04.02注释
                    IF NOT  _bIsGroupMember THEN   //04.02 
						_bSegOver:=TRUE;
						IF (_fLastGap<>fGap)AND (stAxis.stAxisStatus.nNcCycleCounter<>0)THEN    //12.30  增加gap更新校验
							_bNegPosStop:=TRUE;
							_fLastGap:=fGap;
						END_IF
						RETURN; 
					ELSE
						IF _pPremover^.stPLCTONC.bEndPosCalDone AND(stAxis.stAxisStatus.nNcCycleCounter=0)THEN 
							IF _fSetPos<(_pPremover^.stPLCTONC.stEndPosition.fPosition+_fGroupInGap) THEN 
								 _fPrePosition:=_pPremover^.stPLCTONC.stEndPosition.fPosition+_fGroupInGap;
							ELSE
								_fPrePosition:=_fSetPos;
							END_IF
						ELSE
	                        _bSegOver:=TRUE;
							IF (_fLastGap<>fGap)AND (stAxis.stAxisStatus.nNcCycleCounter<>0)THEN    //12.30  增加gap更新校验
								_bNegPosStop:=TRUE;
								_fLastGap:=fGap;
							END_IF
							RETURN;
						END_IF
					END_IF 
				END_IF
			
		END_IF
		
	END_IF
	
	
	IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
		IF (_fSetPos<=_fPrePosition)THEN
			stAxis.stPLCTONC.stEndPosition.fPosition:=_fSetPos;
		ELSE
			stAxis.stPLCTONC.stEndPosition.fPosition:=_fPrePosition;
		END_IF
	ELSE
		IF(_fSetPos>_fPrePosition)THEN
			stAxis.stPLCTONC.stEndPosition.fPosition:=_fSetPos;
		ELSE
			stAxis.stPLCTONC.stEndPosition.fPosition:=_fPrePosition;
		END_IF
	END_IF
	stAxis.stPLCTONC.fTargetVelocity:=_fSetVelo;
	
    stAxis.stPLCTONC.stEndPosition.fAccleration:=_fAcc;
    stAxis.stPLCTONC.stEndPosition.fDeceleration:=_fDec;
    stAxis.stPLCTONC.stEndPosition.fbJerk:=fJerk;
	IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
	    _fDistance:=stAxis.stPLCTONC.stEndPosition.fPosition-stAxis.stPLCTONC.stStartPosition.fPosition;
	ELSE
		_fDistance:=ABS(stAxis.stPLCTONC.stEndPosition.fPosition-stAxis.stPLCTONC.stStartPosition.fPosition);
	END_IF
	
	IF (_fDistance<=0) THEN      //11.26
		
		IF (FTS_LTrunc(stAxis.stPLCTONC.stEndPosition.fPosition)=FTS_LTrunc(_fSetPos))THEN
			_bSegDone:=TRUE;
		     RETURN ;
		ELSE
			_bSegOver:=TRUE;
		    RETURN ;
		END_IF
		IF (_fLastGap<>fGap)AND (stAxis.stAxisStatus.nNcCycleCounter<>0)THEN    //12.30  增加gap更新校验
			// _bParamError:=TRUE;
	        // nErrorID:=29681;
			_bNegPosStop:=TRUE;
			_fLastGap:=fGap;
	    END_IF
	END_IF

ELSE
	IF(_pNextRoadmover^.stNcTOPLC.nAxisId=0)THEN
		stAxis.stPLCTONC.stEndPosition.fPosition:=_fSetPos;
		stAxis.stPLCTONC.stEndPosition.fVelocity:=0;
		stAxis.stPLCTONC.stEndPosition.fAccleration:=_fAcc;
		stAxis.stPLCTONC.stEndPosition.fDeceleration:=_fDec;
		stAxis.stPLCTONC.stEndPosition.fbJerk:=fJerk;
		IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
			_fDistance:=stAxis.stPLCTONC.stEndPosition.fPosition-stAxis.stPLCTONC.stStartPosition.fPosition;
		ELSE
			_fDistance:=ABS(stAxis.stPLCTONC.stEndPosition.fPosition-stAxis.stPLCTONC.stStartPosition.fPosition);
		END_IF
		
		IF (_fDistance<=0) THEN 
			_bSegDone:=TRUE;
			RETURN ;
		END_IF
	 ELSE //nextroad   04.18
		 A_NextRoadMoverCheck();
		 stAxis.stPLCTONC.stEndPosition.fPosition:=_fNewPrePosition;
		 stAxis.stPLCTONC.stEndPosition.fVelocity:=0;
		 stAxis.stPLCTONC.stEndPosition.fAccleration:=_fAcc;
		 stAxis.stPLCTONC.stEndPosition.fDeceleration:=_fDec;
		 stAxis.stPLCTONC.stEndPosition.fbJerk:=fJerk;
		 IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
			_fDistance:=stAxis.stPLCTONC.stEndPosition.fPosition-stAxis.stPLCTONC.stStartPosition.fPosition;
		 ELSE
			_fDistance:=ABS(stAxis.stPLCTONC.stEndPosition.fPosition-stAxis.stPLCTONC.stStartPosition.fPosition);
		 END_IF
		
		 IF (_fDistance<=0) THEN 
			//_bSegDone:=TRUE;
			//RETURN ;
			IF (FTS_LTrunc(stAxis.stPLCTONC.stEndPosition.fPosition)=FTS_LTrunc(_fSetPos))THEN
				_bSegDone:=TRUE;
				 RETURN ;
			ELSE
				_bSegOver:=TRUE;
				RETURN ;
			END_IF
		 END_IF
		 
	 END_IF
END_IF 
//_fGapSet:=_pPremover^.stAxisStatus.stPathRef.fGap+stAxis.stAxisParam.fClampLength*0.5;
(*判断当前动子和前动子的间距
   1. <设定阀值，如果速度不相等，将当前动子速度设置为前动子速度
   2. >设定阀值，等待间距拉开 
*)
IF (_pPremover^.stNcTOPLC.nAxisId<>0) THEN 
   _fGapSet:=_pPremover^.stAxisParam.fClampLength*0.5 +_fGap;
ELSE
	IF(_pNextRoadmover^.stNcTOPLC.nAxisId<>0)THEN
		_fGapSet:=_pNextRoadmover^.stAxisParam.fClampLength*0.5 +_fGap;
	ELSE
	   _fGapSet:=0;
	END_IF
    
END_IF

IF _bIsGroupMember THEN   //03.31  重新更新_fGapSet 控制前后动子的间距
	_fGapSet:=_fGroupInGap*0.5;
END_IF

(*IF (_pPremover^.stNcTOPLC.nAxisId<>0)AND NOT bCollsionNotValid  AND (stAxis.stAxisStatus.nNcCycleCounter=0)   THEN    //01.15
	//IF (ABS(_fRealDis-_fGapSet)<fDealtGap)THEN   //02.20 注释
	IF (_fRealDis>=_fGapSet) THEN  //02.20 保证前动子路径动态更新
		IF (_fRealDis<=(_fGapSet+fDealtGap))THEN
			 IF (stAxis.stPLCTONC.fTargetVelocity>_pPremover^.stPLCTONC.fTargetVelocity)AND(_pPremover^.stPLCTONC.fTargetVelocity<>0)THEN
				
				stAxis.stPLCTONC.fTargetVelocity:=_pPremover^.stPLCTONC.fTargetVelocity;
				
			 END_IF
		END_IF
	ELSE
		RETURN ;
	END_IF
ELSE  //判断下一路段
	IF (_pNextRoadmover^.stNcTOPLC.nAxisId<>0)AND NOT bCollsionNotValid  AND (stAxis.stAxisStatus.nNcCycleCounter=0)THEN
		IF (_fRealDis>=_fGapSet) THEN  //02.20 保证前动子路径动态更新
			IF (_fRealDis<=(_fGapSet+fDealtGap))THEN
					 IF (stAxis.stPLCTONC.fTargetVelocity>_pNextRoadmover^.stPLCTONC.fTargetVelocity)AND(_pNextRoadmover^.stPLCTONC.fTargetVelocity<>0)THEN
						
						stAxis.stPLCTONC.fTargetVelocity:=_pNextRoadmover^.stPLCTONC.fTargetVelocity;
						
					 END_IF
				END_IF
			ELSE
				RETURN ;
			END_IF
	END_IF
END_IF*)  //07.02

IF (_pPremover^.stNcTOPLC.nAxisId<>0)AND NOT bCollsionNotValid  AND (stAxis.stAxisStatus.nNcCycleCounter=0)   THEN    //01.15
	IF (_fRealDis>=_fGapSet) THEN
		stAxis.stPLCTONC.fDealtGap:=_fRealDis-_fGapSet+fDealtGap+0.5*_pPremover^.stPLCTONC.fTargetVelocity*_pPremover^.stPLCTONC.fTargetVelocity/_fDec;   //计算dealtGap 06.30
		IF  stAxis.stPLCTONC.fDealtGap<>0 THEN 
			IF (_fRealDis<=(_fGapSet+stAxis.stPLCTONC.fDealtGap))THEN
				IF (stAxis.stPLCTONC.fTargetVelocity>_pPremover^.stPLCTONC.fTargetVelocity)AND(_pPremover^.stPLCTONC.fTargetVelocity<>0)THEN
					stAxis.stPLCTONC.fTargetVelocity:=_pPremover^.stPLCTONC.fTargetVelocity;
				END_IF
			END_IF
		ELSE
			IF (_fRealDis<=(_fGapSet+fDealtGap))THEN
				IF (stAxis.stPLCTONC.fTargetVelocity>_pPremover^.stPLCTONC.fTargetVelocity)AND(_pPremover^.stPLCTONC.fTargetVelocity<>0)THEN
					stAxis.stPLCTONC.fTargetVelocity:=_pPremover^.stPLCTONC.fTargetVelocity;
				END_IF
			END_IF
		END_IF
		(*IF (_fRealDis<=(_fGapSet+fDealtGap))THEN
			IF (stAxis.stPLCTONC.fTargetVelocity>_pPremover^.stPLCTONC.fTargetVelocity)AND(_pPremover^.stPLCTONC.fTargetVelocity<>0)THEN
				stAxis.stPLCTONC.fTargetVelocity:=_pPremover^.stPLCTONC.fTargetVelocity;
			END_IF
	    END_IF*)  //06.30
	ELSE
		RETURN ;
	END_IF
ELSE
	// 03.18增加下一段距离判断
	IF (_pNextRoadmover^.stNcTOPLC.nAxisId<>0)AND NOT bCollsionNotValid  AND (stAxis.stAxisStatus.nNcCycleCounter=0)   THEN    //01.15
		IF (_fRealDis>=_fGapSet) THEN
			stAxis.stPLCTONC.fDealtGap:=_fRealDis-_fGapSet+fDealtGap+0.5*_pNextRoadmover^.stPLCTONC.fTargetVelocity*_pNextRoadmover^.stPLCTONC.fTargetVelocity/_fDec;   //计算dealtGap 06.30
			IF  stAxis.stPLCTONC.fDealtGap<>0 THEN 
				IF (_fRealDis<=(_fGapSet+stAxis.stPLCTONC.fDealtGap))THEN
					IF (stAxis.stPLCTONC.fTargetVelocity>_pNextRoadmover^.stPLCTONC.fTargetVelocity)AND(_pNextRoadmover^.stPLCTONC.fTargetVelocity<>0)THEN
						stAxis.stPLCTONC.fTargetVelocity:=_pNextRoadmover^.stPLCTONC.fTargetVelocity;
					END_IF
				END_IF
			ELSE
				IF (_fRealDis<=(_fGapSet+fDealtGap))THEN
					IF (stAxis.stPLCTONC.fTargetVelocity>_pNextRoadmover^.stPLCTONC.fTargetVelocity)AND(_pNextRoadmover^.stPLCTONC.fTargetVelocity<>0)THEN
						stAxis.stPLCTONC.fTargetVelocity:=_pNextRoadmover^.stPLCTONC.fTargetVelocity;
					END_IF
				END_IF
			END_IF
			(*IF (_fRealDis<=(_fGapSet+fDealtGap))THEN
				IF (stAxis.stPLCTONC.fTargetVelocity>_pNextRoadmover^.stPLCTONC.fTargetVelocity)AND(_pNextRoadmover^.stPLCTONC.fTargetVelocity<>0)THEN
					stAxis.stPLCTONC.fTargetVelocity:=_pNextRoadmover^.stPLCTONC.fTargetVelocity;
				END_IF
			END_IF*)  //06.30 
		ELSE
			RETURN ;
		END_IF
	END_IF
END_IF
// 06.18 增加前后动子重新触发指令时速度限制
IF (_pPremover^.stNcTOPLC.nAxisId<>0)AND NOT bCollsionNotValid  THEN
   IF (stAxis.stAxisStatus.nNcCycleCounter<>0)  THEN    //01.15
		IF _pPremover^.stAxisStatus.nNcCycleCounter<>0 AND (stAxis.stAxisStatus.stPathRef.fTargetVelocity=_pPremover^.stAxisStatus.stPathRef.fTargetVelocity) THEN
			IF  stAxis.stPLCTONC.fDealtGap<>0 THEN 
				IF _fSetVelo>stAxis.stAxisStatus.stPathRef.fTargetVelocity AND (_fRealDis<=(_fGapSet+stAxis.stPLCTONC.fDealtGap)) THEN
					stAxis.stPLCTONC.fTargetVelocity:=stAxis.stAxisStatus.stPathRef.fTargetVelocity;
				END_IF
			ELSE
				IF _fSetVelo>stAxis.stAxisStatus.stPathRef.fTargetVelocity AND (_fRealDis<=(_fGapSet+fDealtGap)) THEN
					stAxis.stPLCTONC.fTargetVelocity:=stAxis.stAxisStatus.stPathRef.fTargetVelocity;
				END_IF
			END_IF
		END_IF
   END_IF 
ELSE
	IF (stAxis.stAxisStatus.nNcCycleCounter<>0)   THEN    //01.15
		IF _pNextRoadmover^.stAxisStatus.nNcCycleCounter<>0 AND (stAxis.stAxisStatus.stPathRef.fTargetVelocity=_pNextRoadmover^.stAxisStatus.stPathRef.fTargetVelocity) THEN
			IF  stAxis.stPLCTONC.fDealtGap<>0 THEN 
				IF _fSetVelo>stAxis.stAxisStatus.stPathRef.fTargetVelocity AND (_fRealDis<=(_fGapSet+fDealtGap)) THEN
					stAxis.stPLCTONC.fTargetVelocity:=stAxis.stAxisStatus.stPathRef.fTargetVelocity;
				END_IF
			 ELSE
				 IF _fSetVelo>stAxis.stAxisStatus.stPathRef.fTargetVelocity AND (_fRealDis<=(_fGapSet+fDealtGap)) THEN
					stAxis.stPLCTONC.fTargetVelocity:=stAxis.stAxisStatus.stPathRef.fTargetVelocity;
				 END_IF
			 END_IF
		END_IF
   END_IF 
END_IF

IF NOT bCollsionNotValid THEN 
	IF (stAxis.stPLCTONC.stEndPosition.fPosition<>fPosition) THEN 
		_bTargetDiff:=TRUE;
	ELSE
		_bTargetDiff:=FALSE;
	END_IF 
END_IF 


(****************** path time calculate*******************)
IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
	stAxis.stAxisStatus.bPositiveDirection:=TRUE;
	stAxis.stAxisStatus.bNegativeDirection:=FALSE;
ELSE
    stAxis.stAxisStatus.bPositiveDirection:=FALSE;
	stAxis.stAxisStatus.bNegativeDirection:=TRUE;
END_IF

_bPreGeneSegDone:=TRUE;
_fLastGap:=fGap;      //12.26


