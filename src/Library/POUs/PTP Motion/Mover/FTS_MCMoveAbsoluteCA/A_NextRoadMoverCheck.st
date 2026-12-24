// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Mover/FTS_MCMoveAbsoluteCA/A_NextRoadMoverCheck
// === IMPLEMENTATION ===
// 动子分为运动和停止状态
// 细分动子在road1和road2两种情况,静止状态动子一定再road2上面
//运动情况 
// 先计算距离 后坐标转换
IF (_pNextRoadmover^.stPLCTONC.nRoadID_1<>0)THEN   //03.21 指令判断
	IF (_pNextRoadmover^.stPLCTONC.stStartPosition.nRoadID=stAxis.stNcTOPLC.nCuRoadID)THEN// 起点road2
			IF (_eNextRoadDirection=E_Direction.DIRECTION_POSITIVE)THEN
				   _fPrePositionTemp:=FC_FindPosition(pPathData:=_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath )-_fGap;
				   _fPrePosition:=FC_TransformPosition(fOffset:=-_fCuRoadLength , fPosition:=_fPrePositionTemp );    //坐标转换;
			ELSE
				  _fPrePositionTemp:=FC_FindPosition(pPathData:=_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath )+_fGap;
				  _fPrePosition:=FC_TransformPosition(fOffset:=0 , fPosition:=-_fPrePositionTemp );    //坐标转换;
			END_IF
				
	ELSE   // 起点road2,坐标不做转换
				  //运动情况 
			IF (_eNextRoadDirection=E_Direction.DIRECTION_POSITIVE)THEN
				_fPrePositionTemp:=FC_FindPosition(pPathData:=_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath )-_fGap;
				_fPrePosition:=_fPrePositionTemp;
			ELSE
				_fPrePositionTemp:=FC_FindPosition(pPathData:=_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath )+_fGap;
				_fPrePosition:=_fNextRoadLength-_fPrePositionTemp;
				
		   END_IF	
	END_IF
ELSE
	IF (_eNextRoadDirection=E_Direction.DIRECTION_POSITIVE)THEN
		_fPrePositionTemp:=FC_FindPosition(pPathData:=_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath )-_fGap;
		_fPrePosition:=_fPrePositionTemp;
	ELSE
		_fPrePositionTemp:=FC_FindPosition(pPathData:=_pNextRoadmover^.stAxisStatus.stPathRef.aSafePath )+_fGap;
		_fPrePosition:=_fNextRoadLength-_fPrePositionTemp;
    END_IF

END_IF

//静止情况 只有road2
IF (_pNextRoadmover^.stAxisStatus.nNcCycleCounter=0)THEN      //premover is not ready	
	IF (_eNextRoadDirection=E_Direction.DIRECTION_POSITIVE)THEN
		_fPrePosition:=_pNextRoadmover^.stNcTOPLC.fActPos-_pNextRoadmover^.stAxisParam.fClampLength*0.5-_fGap;
	ELSE
		_fPrePosition:=_fNextRoadLength-(_pNextRoadmover^.stNcTOPLC.fActPos+_pNextRoadmover^.stAxisParam.fClampLength*0.5+_fGap);
	END_IF
	
END_IF

//根据方向分4种情况讨论可达位置	    
IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
	
	_fNextNewPrePosition:=FC_TransformPosition(fOffset:=_fCuRoadLength , fPosition:=_fPrePosition );    //坐标转换
	IF (_fNextNewPrePosition>_fSetPos)THEN
		_fNewPrePosition:=_fSetPos;
    ELSE
		_fNewPrePosition:=_fNextNewPrePosition;
    END_IF
	
ELSE
	
	_fNextNewPrePosition:=FC_TransformPosition(fOffset:=0 , fPosition:=-_fPrePosition );    //坐标转换
    IF (_fNextNewPrePosition<_fSetPos)THEN
		_fNewPrePosition:=_fSetPos;
    ELSE
		_fNewPrePosition:=_fNextNewPrePosition;
	END_IF
END_IF

