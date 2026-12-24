// PATH: _root/Device/Plc Logic/Application/Library/POUs/Gearing/FTS_MCGearIn/A_ParamCheck
// === IMPLEMENTATION ===
//参数校验
IF (ADR(stMasterAxis)=0)THEN 
	_bParamError:=TRUE;  
	 nErrorID:=30379;
    RETURN;	
END_IF

IF ADR(stMasterAxis)=ADR(stSlaveAxis)THEN 
     _bParamError:=TRUE;  
	 nErrorID:=30380;
     RETURN; 
		
END_IF

(*IF (stMasterAxis.stAxisStatus.nNcCycleCounter<>0) THEN 
	_bParamError:=TRUE;  
	nErrorID:=30381;
     RETURN; 
END_IF*)

_fClampLength:=stSlaveAxis.stAxisParam.fClampLength*0.5;

IF (fAcceleration=0) THEN 
	_fAcc:=stSlaveAxis.stAxisParam.stDynamicDefault.fDefaultAccelaration;
ELSE
	_fAcc:=ABS(fAcceleration);
END_IF
IF (fDeceleration=0) THEN
   _fDec:=stSlaveAxis.stAxisParam.stDynamicDefault.fDefaultDeceleration;
ELSE 
   _fDec:=ABS(fDeceleration);
END_IF
_nSysType:=stSlaveAxis.stAxisParam.stRoadParam.nSysType;


//速度计算
IF (nRatioDenominator<>0) AND (nRatioNumerator<>0)THEN 
  
   _fGearRatio :=ABS(DINT_TO_REAL(nRatioNumerator)/ UDINT_TO_REAL(nRatioDenominator));
ELSE
	_fGearRatio :=1.0;
END_IF
