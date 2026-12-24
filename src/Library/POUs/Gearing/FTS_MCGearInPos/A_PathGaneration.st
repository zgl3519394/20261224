// PATH: _root/Device/Plc Logic/Application/Library/POUs/Gearing/FTS_MCGearInPos/A_PathGaneration
// === IMPLEMENTATION ===

stSlaveAxis.stPLCTONC.nSysType:=_nSysType;
//速度计算
IF (nRatioDenominator<>0) AND (nRatioNumerator<>0)THEN 
   //_fSetVelo:=fVelocity *ABS(nRatioNumerator)/ ABS(nRatioDenominator);
   IF (_fSetVelo>=stSlaveAxis.stAxisParam.stDynamicDefault.fMaxVelocity) THEN 
	   _fSetVelo:=stSlaveAxis.stAxisParam.stDynamicDefault.fMaxVelocity;
   ELSIF(_fSetVelo<=stSlaveAxis.stAxisParam.stDynamicDefault.fDefaultVelocity)THEN 
	   _fSetVelo:=stSlaveAxis.stAxisParam.stDynamicDefault.fDefaultVelocity;
   ELSE
	   ;
   END_IF
   //stSlaveAxis.stAxisStatus.stPathRef.fVeloRatio:=ABS(nRatioNumerator)/ ABS(nRatioDenominator);
   stSlaveAxis.stPLCTONC.fGearRatio:=ABS(nRatioNumerator)/ ABS(nRatioDenominator);
ELSE
	//_fSetVelo:=stMasterAxis.stAxisStatus.stPathRef.fTargetVelocity;
	//_fSetVelo:=fVelocity;
	//stSlaveAxis.stAxisStatus.stPathRef.fVeloRatio:=1;
	stSlaveAxis.stPLCTONC.fGearRatio:=1;
END_IF

//主轴参数
IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
    stSlaveAxis.stPLCTONC.stMasterParam.fStartPos:=fMasterSyncPosition-ABS(fMasterStartDistance);
ELSE
	stSlaveAxis.stPLCTONC.stMasterParam.fStartPos:=fMasterSyncPosition+ABS(fMasterStartDistance);
END_IF
stSlaveAxis.stPLCTONC.stMasterParam.fEndPos:=fMasterSyncPosition;

stSlaveAxis.stAxisStatus.pMaster:=ADR(stMasterAxis);

(**
   1. 主轴未启动，等待
   2. 主轴位置位置大于startposition 一定阈值
   3. 
*)
(*IF (stMasterAxis.stNcTOPLC.fActVelo=0)THEN    //主轴未启动，等待
	RETURN;
END_IF*)
//IF stMasterAxis.stAxisStatus.bPositiveDirection THEN
IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
	IF (stMasterAxis.stNcTOPLC.fActPos<stSlaveAxis.stPLCTONC.stMasterParam.fStartPos)THEN   //等待触发
		
		RETURN;
	ELSIF (stMasterAxis.stNcTOPLC.fActPos-stSlaveAxis.stPLCTONC.stMasterParam.fStartPos)>fDealtPos THEN 
		_bGearParamErr:=TRUE;
		 nErrorId:=30394; 
		RETURN ;
	ELSE
		;
	END_IF
ELSE
	IF (stMasterAxis.stNcTOPLC.fActPos>stSlaveAxis.stPLCTONC.stMasterParam.fStartPos)THEN   //等待触发
		
		RETURN;
	ELSIF ((stMasterAxis.stNcTOPLC.fActPos-stSlaveAxis.stPLCTONC.stMasterParam.fStartPos)<-fDealtPos) THEN 
		_bGearParamErr:=TRUE;
		 nErrorId:=30394; 
		RETURN ;
	ELSE
		;
	END_IF
END_IF

_fStartPos:=stSlaveAxis.stNcTOPLC.fActPos;
stSlaveAxis.stPLCTONC.stStartPosition.fPosition:=stSlaveAxis.stNcTOPLC.fActPos;
stSlaveAxis.stPLCTONC.stStartPosition.fVelocity:=stSlaveAxis.stNcTOPLC.fActVelo;
stSlaveAxis.stPLCTONC.stStartPosition.fAccleration:=_fAcc;
stSlaveAxis.stPLCTONC.stStartPosition.fDeceleration:=_fDec;
stSlaveAxis.stPLCTONC.stStartPosition.fbJerk:=fJerk;

IF (_nSysType=3) THEN
    stSlaveAxis.stPLCTONC.stEndPosition.fPosition:=fSlaveSyncPosition+stSlaveAxis.stNcTOPLC.nModuloSetTurns*stSlaveAxis.stNcTOPLC.fModuloFactor;     //绝对位置
ELSE
    stSlaveAxis.stPLCTONC.stEndPosition.fPosition:=fSlaveSyncPosition;
END_IF 
stSlaveAxis.stPLCTONC.stEndPosition.fVelocity:=_fSetVelo;
stSlaveAxis.stPLCTONC.stEndPosition.fAccleration:=fAcceleration;
stSlaveAxis.stPLCTONC.stEndPosition.fDeceleration:=fDeceleration;
stSlaveAxis.stPLCTONC.stEndPosition.fbJerk:=fJerk;
stSlaveAxis.stPLCTONC.fTargetVelocity:=_fSetVelo;


IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
	_fDistance:=stSlaveAxis.stPLCTONC.stEndPosition.fPosition-stSlaveAxis.stPLCTONC.stStartPosition.fPosition;
	
ELSE
    _fDistance:=ABS(stSlaveAxis.stPLCTONC.stEndPosition.fPosition-stSlaveAxis.stPLCTONC.stStartPosition.fPosition);

END_IF

IF (_nSysType=3) THEN
     _fSlaveSyncPos:=fSlaveSyncPosition+stSlaveAxis.stNcTOPLC.nModuloSetTurns*stSlaveAxis.stNcTOPLC.fModuloFactor;
ELSE
	_fSlaveSyncPos:=fSlaveSyncPosition;
END_IF

IF (_fDistance<=0) THEN 
	_bGearParamErr:=TRUE;
	nErrorId:=30395; 
	RETURN ;
END_IF


//速度最大值或最小值校验
_fDeat_X:=ABS(fMasterStartDistance);
_fbTraPlanning.strStartPoint.fPosition:=0;
IF (stMasterAxis.stNcTOPLC.fActVelo<>0)  THEN
    _fbTraPlanning.strStartPoint.fVelocity :=stSlaveAxis.stNcTOPLC.fActVelo/stMasterAxis.stNcTOPLC.fActVelo;
ELSE
	_fbTraPlanning.strStartPoint.fVelocity :=0;
END_IF

IF (_fDeat_X<=0)THEN 
	RETURN;
END_IF
_fbTraPlanning.strEndPoint.fPosition:=ABS(fSlaveSyncPosition-_fStartPos)/_fDeat_X;

//_fbTraPlanning.strEndPoint.fVelocity:=stSlaveAxis.stAxisStatus.stPathRef.fVeloRatio;
_fbTraPlanning.strEndPoint.fVelocity:=stSlaveAxis.stPLCTONC.fGearRatio;
_stPolynom5Factor:=_fbTraPlanning.M_Ploynom3(fTheat_Start:=0 ,
               fTheat_End:=1  );

_fVelo_De:=-_stPolynom5Factor.fA2/(3*_stPolynom5Factor.fA3);

// 分三个区间讨论最大值
IF (_fVelo_De>1) THEN
	
	// 开口向上 在（0,1)单调减  向下 在（0,1)单调减  
	_fVelo_Max:=_stPolynom5Factor.fA1*fVelocity;
    _fVelo_Min:=(_stPolynom5Factor.fA1+2*_stPolynom5Factor.fA2+3*_stPolynom5Factor.fA3)*fVelocity;
	
    IF (_fVelo_Max>stSlaveAxis.stAxisParam.stDynamicDefault.fMaxVelocity)THEN 
		_bGearParamErr:=TRUE;
		nErrorId:=30396;
	    RETURN ;
    END_IF
	IF (_fVelo_Min<=0)THEN 
		_bGearParamErr:=TRUE;
		nErrorId:=30397; 
	    RETURN ;
	END_IF
ELSIF (_fVelo_De<=1)AND (_fVelo_De>=0)THEN    //区间内判断，区间外说明区间是单调的 ，定义域(0-1)
	_fVelo_Max:=(_stPolynom5Factor.fA1+2*_stPolynom5Factor.fA2*_fVelo_De+3*_stPolynom5Factor.fA3*_fVelo_De*_fVelo_De)*fVelocity;
	IF (_stPolynom5Factor.fA3>0)THEN   //开口向上，判断最小值
		_fVelo_Max1:=_stPolynom5Factor.fA1*fVelocity;
		_fVelo_Max2:=(_stPolynom5Factor.fA1+2*_stPolynom5Factor.fA2+3*_stPolynom5Factor.fA3)*fVelocity;
		_fVelo_Max:=MAX(_fVelo_Max1,_fVelo_Max2);
		IF (_fVelo_Max>stSlaveAxis.stAxisParam.stDynamicDefault.fMaxVelocity)THEN 
			_bGearParamErr:=TRUE;
			nErrorId:=30396;
	         RETURN ;
		END_IF
		_fVelo_Min:=(_stPolynom5Factor.fA1+2*_stPolynom5Factor.fA2*_fVelo_De+3*_stPolynom5Factor.fA3*_fVelo_De*_fVelo_De)*fVelocity;
		IF (_fVelo_Min<0)THEN 
		   _bGearParamErr:=TRUE;
		   nErrorId:=30397;
	       RETURN ;
	    END_IF
    ELSE
		_fVelo_Max:=(_stPolynom5Factor.fA1+2*_stPolynom5Factor.fA2*_fVelo_De+3*_stPolynom5Factor.fA3*_fVelo_De*_fVelo_De)*fVelocity;
		IF (_fVelo_Max>stSlaveAxis.stAxisParam.stDynamicDefault.fMaxVelocity)THEN 
			_bGearParamErr:=TRUE;
			nErrorId:=30396;
	         RETURN ;
		END_IF
		_fVelo_Min1:=_stPolynom5Factor.fA1*fVelocity;
		_fVelo_Min2:=(_stPolynom5Factor.fA1+2*_stPolynom5Factor.fA2+3*_stPolynom5Factor.fA3)*fVelocity;
		_fVelo_Min:=MIN(_fVelo_Min1,_fVelo_Min2);
		IF (_fVelo_Min<0)THEN 
		   _bGearParamErr:=TRUE;
		   nErrorId:=30397;
	        RETURN ;
	    END_IF
	END_IF
ELSE
	IF (_stPolynom5Factor.fA3>0)THEN   //开口向上，单调增
		_fVelo_Max:=(_stPolynom5Factor.fA1+2*_stPolynom5Factor.fA2+3*_stPolynom5Factor.fA3)*fVelocity;
		_fVelo_Min:=_stPolynom5Factor.fA1*fVelocity;
	ELSE    //开口向下，单调减
		_fVelo_Max:=_stPolynom5Factor.fA1*fVelocity;
		_fVelo_Min:=(_stPolynom5Factor.fA1+2*_stPolynom5Factor.fA2+3*_stPolynom5Factor.fA3)*fVelocity;
	END_IF
    IF (_fVelo_Max>stSlaveAxis.stAxisParam.stDynamicDefault.fMaxVelocity)THEN 
		_bGearParamErr:=TRUE;
		nErrorId:=30396;
	    RETURN ;
    END_IF
	IF (_fVelo_Min<0)THEN 
		_bGearParamErr:=TRUE;
		nErrorId:=30397;
	    RETURN ;
	END_IF
END_IF

IF (eDirection=E_Direction.DIRECTION_POSITIVE) THEN
	IF (_pPremover^.stNcTOPLC.nAxisId<>0) AND  NOT bCollsionNotValid THEN
		 _fPrePosition:=_pPremover^.stNcTOPLC.fActPos -_fGap-_pPremover^.stAxisParam.fClampLength*0.5;
	     IF (_pPremover^.stNcTOPLC.fActPos<stSlaveAxis.stNcTOPLC.fActPos)AND  (_nSysType=3) THEN
			 _fPrePosition:=_pPremover^.stNcTOPLC.fActPos+stSlaveAxis.stNcTOPLC.fModuloFactor-_fGap-_fClampLength-_pPremover^.stAxisParam.fClampLength*0.5;
		 END_IF
	
		IF _fPrePosition<fSlaveSyncPosition THEN
			_bGearParamErr:=TRUE;
			 nErrorId:=30398;
			 RETURN ;
		END_IF
	END_IF	
ELSE
	IF (_pPremover^.stNcTOPLC.nAxisId<>0)AND  NOT bCollsionNotValid THEN
		 _fPrePosition:=_pPremover^.stNcTOPLC.fActPos+_fGap+_pPremover^.stAxisParam.fClampLength*0.5;
	    IF (_pPremover^.stNcTOPLC.fActPos>stSlaveAxis.stNcTOPLC.fActPos)AND  (_nSysType=3) THEN
			 _fPrePosition:=_pPremover^.stNcTOPLC.fActPos-stSlaveAxis.stNcTOPLC.fModuloFactor+_fGap+_pPremover^.stAxisParam.fClampLength*0.5;
		END_IF
		IF _fPrePosition>fSlaveSyncPosition THEN
			_bGearParamErr:=TRUE;
			 nErrorId:=30398;
			 RETURN ;
	    END_IF
	END_IF
	
	
END_IF

_bPathCalDone:=TRUE;


