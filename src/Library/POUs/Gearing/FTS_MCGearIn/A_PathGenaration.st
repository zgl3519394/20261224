// PATH: _root/Device/Plc Logic/Application/Library/POUs/Gearing/FTS_MCGearIn/A_PathGenaration
// === IMPLEMENTATION ===
// gap

IF (stMasterAxis.stAxisStatus.stPathRef.fGap<>0)THEN 
    stSlaveAxis.stAxisStatus.stPathRef.fGap:= stMasterAxis.stAxisStatus.stPathRef.fGap-stMasterAxis.stAxisParam.fClampLength*0.5
                                                 +stSlaveAxis.stAxisParam.fClampLength*0.5;
ELSE
	stSlaveAxis.stAxisStatus.stPathRef.fGap:= ABS(stMasterAxis.stAxisParam.fGap);
END_IF

//速度计算
(*IF (nRatioDenominator<>0) AND (nRatioNumerator<>0)THEN 
  
   stSlaveAxis.stPLCTONC.fGearRatio:=ABS(DINT_TO_REAL(nRatioNumerator)/ UDINT_TO_REAL(nRatioDenominator));
ELSE
	stSlaveAxis.stPLCTONC.fGearRatio:=1.0;
END_IF*)
// slave direction
IF stMasterAxis.stAxisStatus.bPositiveDirection THEN
	stSlaveAxis.stAxisStatus.bPositiveDirection:=TRUE;
	stSlaveAxis.stAxisStatus.bNegativeDirection:=FALSE;
	_eDirection:=1;
ELSE
    stSlaveAxis.stAxisStatus.bPositiveDirection:=FALSE;
	stSlaveAxis.stAxisStatus.bNegativeDirection:=TRUE;
	_eDirection:=3;
END_IF

 _nSysType:=stSlaveAxis.stAxisStatus.pMaster^.stPLCTONC.nSysType;
stSlaveAxis.stPLCTONC.nSysType:=_nSysType;



