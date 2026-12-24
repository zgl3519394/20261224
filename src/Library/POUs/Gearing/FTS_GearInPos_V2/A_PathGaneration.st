// PATH: _root/Device/Plc Logic/Application/Library/POUs/Gearing/FTS_GearInPos_V2/A_PathGaneration
// === IMPLEMENTATION ===

stSlaveAxis.stPLCTONC.nSysType:=_nSysType;

// slave direction
IF stMasterAxis.stAxisStatus.bPositiveDirection THEN
	stSlaveAxis.stAxisStatus.bPositiveDirection:=TRUE;
	stSlaveAxis.stAxisStatus.bNegativeDirection:=FALSE;
ELSE
    stSlaveAxis.stAxisStatus.bPositiveDirection:=FALSE;
	stSlaveAxis.stAxisStatus.bNegativeDirection:=TRUE;
END_IF

//速度计算
IF (nRatioDenominator<>0) AND (nRatioNumerator<>0)THEN 
 
   _fSetVelo:=fVelocity *ABS(nRatioNumerator)/ ABS(nRatioDenominator);
   IF (_fSetVelo>=stSlaveAxis.stAxisParam.stDynamicDefault.fMaxVelocity) THEN 
	   _fSetVelo:=stSlaveAxis.stAxisParam.stDynamicDefault.fMaxVelocity;
   ELSIF(_fSetVelo<=stSlaveAxis.stAxisParam.stDynamicDefault.fDefaultVelocity)THEN 
	   _fSetVelo:=stSlaveAxis.stAxisParam.stDynamicDefault.fDefaultVelocity;
   ELSE
	   ;
   END_IF
   stSlaveAxis.stAxisStatus.stPathRef.fVeloRatio:=ABS(nRatioNumerator)/ ABS(nRatioDenominator);
ELSE
	
	_fSetVelo:=fVelocity;
	stSlaveAxis.stAxisStatus.stPathRef.fVeloRatio:=1;
END_IF
_fVeloRatio:=stSlaveAxis.stAxisStatus.stPathRef.fVeloRatio;

//主轴参数
//stSlaveAxis.stPLCTONC.stMasterParam.fStartPos:=fMasterSyncPosition-fMasterStartDistance;
//stSlaveAxis.stPLCTONC.stMasterParam.fEndPos:=fMasterSyncPosition;

stSlaveAxis.stAxisStatus.pMaster:=ADR(stMasterAxis);
(**
   1. 主轴未启动，等待
   2. 主轴位置位置大于startposition 一定阈值
   3. 
*)
(*IF (stMasterAxis.stNcTOPLC.fActVelo=0)THEN    //主轴未启动，等待
	RETURN;
END_IF*)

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
stSlaveAxis.stPLCTONC.fTargetVelocity:=_fSetVelo*1.2;

IF (stSlaveAxis.stAxisStatus.bPositiveDirection)THEN
	_fDistance:=stSlaveAxis.stPLCTONC.stEndPosition.fPosition-stSlaveAxis.stPLCTONC.stStartPosition.fPosition;
	
ELSE
    _fDistance:=ABS(stSlaveAxis.stPLCTONC.stEndPosition.fPosition-stSlaveAxis.stPLCTONC.stStartPosition.fPosition);

END_IF

IF (_fDistance<=10) THEN 
	_bGearParamErr:=TRUE;
	RETURN ;
END_IF

_bPathCalDone:=TRUE;


