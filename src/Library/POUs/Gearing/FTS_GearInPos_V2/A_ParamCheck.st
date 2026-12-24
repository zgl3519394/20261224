// PATH: _root/Device/Plc Logic/Application/Library/POUs/Gearing/FTS_GearInPos_V2/A_ParamCheck
// === IMPLEMENTATION ===
//参数校验
IF (ADR(stMasterAxis)=0)THEN 
	_bParamError:=TRUE;  
    RETURN;	
END_IF

IF ADR(stMasterAxis)=ADR(stSlaveAxis)THEN 
     _bParamError:=TRUE;  
     RETURN; 
		
END_IF

//IF (fSlaveSyncPosition=0)OR (fMasterSyncPosition=0) OR (fMasterStartDistance=0)THEN
IF (fSlaveSyncPosition=0)THEN
   _bParamError:=TRUE;  
	RETURN;
END_IF

IF (fGap<>0)THEN 
   _fGap :=_fClampLength+ABS(fGap);
   
ELSE
   _fGap :=_fClampLength+ABS(stSlaveAxis.stAxisParam.fGap);
END_IF

_fClampLength:=stSlaveAxis.stAxisParam.fClampLength*0.5;


IF (fAcceleration=0) THEN 
	_fAcc:=stSlaveAxis.stAxisParam.stDynamicDefault.fDefaultAccelaration;
ELSE
	_fAcc:=ABS(fAcceleration);
	IF (fAcceleration>stSlaveAxis.stAxisParam.stDynamicDefault.fMaxAccelaration)THEN
		_fAcc:=stSlaveAxis.stAxisParam.stDynamicDefault.fMaxAccelaration;
	END_IF
END_IF


IF (fDeceleration=0) THEN
   _fDec:=stSlaveAxis.stAxisParam.stDynamicDefault.fDefaultDeceleration;
ELSE 
	_fDec:=ABS(fDeceleration);
	IF (fDeceleration>stSlaveAxis.stAxisParam.stDynamicDefault.fMaxDeceleration)THEN
		_fDec:=stSlaveAxis.stAxisParam.stDynamicDefault.fMaxDeceleration;
	END_IF
END_IF

IF (_fAcc<>_fDec)THEN
	_fDec:=_fAcc;
END_IF

_nSysType:=stSlaveAxis.stAxisParam.stRoadParam.nSysType;
// 注意接驳线和分叉线
IF (_nSysType=3) THEN
   _fSetPos:= fPosition+stSlaveAxis.stNcTOPLC.nModuloSetTurns*stSlaveAxis.stNcTOPLC.fModuloFactor ;
ELSE
	_fSetPos:= fPosition;
END_IF



