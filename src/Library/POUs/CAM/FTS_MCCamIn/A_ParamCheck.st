// PATH: _root/Device/Plc Logic/Application/Library/POUs/CAM/FTS_MCCamIn/A_ParamCheck
// === IMPLEMENTATION ===
//参数校验
IF (ADR(stMasterAxis)=0)THEN 
	_bParamError:=TRUE;  
	nErrorID:=30429;
    RETURN;	
END_IF

IF ADR(stMasterAxis)=ADR(stSlaveAxis)THEN
	_bParamError:=TRUE; 
    nErrorID:=30430; 
    RETURN;	    
END_IF
(*IF (stCamTable.nCamTableID=0) THEN 
	_bParamError:=TRUE;
END_IF*)

IF (stCamTableID.nElements<2)THEN
	_bParamError:=TRUE;  
	nErrorID:=30431; 
	RETURN;
END_IF

// 设置目标位置校验


//参数赋值
stSlaveAxis.stAxisStatus.pMaster:=ADR(stMasterAxis);
_fClampLength:=stSlaveAxis.stAxisParam.fClampLength*0.5;

IF (fGap<>0)THEN 
   _fGap :=_fClampLength+ABS(fGap);
     
ELSE
  _fGap :=_fClampLength+ABS(stSlaveAxis.stAxisParam.fGap);
 
END_IF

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

stSlaveAxis.stPLCTONC.nSysType:=_nSysType;
IF (_nSysType=1)OR (_nSysType=4) THEN 
	stSlaveAxis.stPLCTONC.nSysType:=2;
END_IF


_fSetPos:=fPosition;

(****************** path time calculate*******************)
IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
	stSlaveAxis.stAxisStatus.bPositiveDirection:=TRUE;
	stSlaveAxis.stAxisStatus.bNegativeDirection:=FALSE;
ELSE
    stSlaveAxis.stAxisStatus.bPositiveDirection:=FALSE;
	stSlaveAxis.stAxisStatus.bNegativeDirection:=TRUE;
END_IF


// 运动模式
IF NOT stCamTableID.bMasterAbsolute  THEN
   IF NOT stCamTableID.bSlaveAbsolute THEN 
	   _eMotionMode:=E_StartMode.MC_STARTMODE_RELATIVE;

    ELSE
	   _eMotionMode:=E_StartMode.MC_STARTMODE_MASTERREL_SLAVEABS; 
	END_IF  
ELSE
    IF NOT stCamTableID.bSlaveAbsolute THEN 
		_eMotionMode:=E_StartMode.MC_STARTMODE_MASTERABS_SLAVEREL;	
	
    ELSE
		_eMotionMode:=E_StartMode.MC_STARTMODE_ABSOLUTE;	
	END_IF  
END_IF


// 数据copy  1 xyava  2 xy
IF (stCamTableID.nPointType=1)  THEN 
	memcpy(ADR(_astCamXYVA) ,stCamTableID.pPointArry,SIZEOF(_astCamXYVA));
	
	_fMaxPos:=0;
	_fMinPos:=0;
	
	FOR _nSubIndex:=0 TO 255  DO
			IF (_astCamXYVA[_nSubIndex].fDy>_fMaxPos)THEN 
				_fMaxPos:=_astCamXYVA[_nSubIndex].fDy;
			END_IF
		    IF (_astCamXYVA[_nSubIndex].fDy<_fMinPos)THEN 
				_fMinPos:=_astCamXYVA[_nSubIndex].fDy;
			END_IF
	END_FOR
ELSE
	memcpy(ADR(_stCamXY) ,stCamTableID.pPointArry,SIZEOF(_stCamXY));
	_fMaxPos:=0;
	_fMinPos:=0;
	FOR _nSubIndex:=0 TO 255  DO
			IF (_stCamXY.afPoint[_nSubIndex,1]>_fMaxPos)THEN 
				_fMaxPos:=_stCamXY.afPoint[_nSubIndex,1];
			END_IF
			IF (_stCamXY.afPoint[_nSubIndex,1]<_fMinPos)THEN 
				_fMinPos:=_stCamXY.afPoint[_nSubIndex,1];
			END_IF
	END_FOR
END_IF

IF (eDirection=E_Direction.DIRECTION_POSITIVE) THEN
	IF (_fMinPos<0)AND((_eMotionMode=E_StartMode.MC_STARTMODE_RELATIVE)OR (_eMotionMode=E_StartMode.MC_STARTMODE_MASTERABS_SLAVEREL))THEN      
		 _bParamError:=TRUE; 
         nErrorID:=30432;  
	     RETURN;
	END_IF
	IF (_pPremover^.stNcTOPLC.nAxisId<>0)AND NOT bCollsionNotValid THEN
		_fPrePosition:=_pPremover^.stNcTOPLC.fActPos -_fGap-_pPremover^.stAxisParam.fClampLength*0.5;
		IF (_eMotionMode=E_StartMode.MC_STARTMODE_RELATIVE)OR (_eMotionMode=E_StartMode.MC_STARTMODE_MASTERABS_SLAVEREL) THEN 
			IF ((stSlaveAxis.stNcTOPLC.fActPos+_fMaxPos)>_fPrePosition) THEN
			   _bParamError:=TRUE; 
			   nErrorID:=30433;  
				RETURN;
			END_IF
			IF ((stSlaveAxis.stNcTOPLC.fActPos+_fMaxPos)>_fSetPos) THEN
				_bParamError:=TRUE; 
				nErrorID:=30434;  
				RETURN;
			END_IF
		ELSE
			IF _fMaxPos >_fPrePosition THEN
			   _bParamError:=TRUE; 
			   nErrorID:=30433;  
				RETURN;
			END_IF
			IF _fMaxPos >_fSetPos THEN
				_bParamError:=TRUE; 
				nErrorID:=30434;  
				RETURN;
			END_IF
		END_IF
	END_IF
	 
ELSE
	IF (_fMaxPos>0)AND((_eMotionMode=E_StartMode.MC_STARTMODE_RELATIVE)OR (_eMotionMode=E_StartMode.MC_STARTMODE_MASTERABS_SLAVEREL))THEN      
		 _bParamError:=TRUE; 
         nErrorID:=30432;  
	     RETURN;
	END_IF
	IF (_pPremover^.stNcTOPLC.nAxisId<>0)AND NOT bCollsionNotValid THEN
        _fPrePosition:=_pPremover^.stNcTOPLC.fActPos+fGap+_pPremover^.stAxisParam.fClampLength*0.5;
		
		IF (_eMotionMode=E_StartMode.MC_STARTMODE_RELATIVE)OR (_eMotionMode=E_StartMode.MC_STARTMODE_MASTERABS_SLAVEREL) THEN 
			IF ((stSlaveAxis.stNcTOPLC.fActPos+_fMinPos)<_fPrePosition) THEN
			   _bParamError:=TRUE; 
			   nErrorID:=30433;  
				RETURN;
			END_IF
			IF ((stSlaveAxis.stNcTOPLC.fActPos+_fMinPos)<_fSetPos) THEN
			   _bParamError:=TRUE; 
			   nErrorID:=30434;  
				RETURN;
			END_IF
		ELSE
			IF _fMinPos <_fPrePosition THEN
			   _bParamError:=TRUE; 
			   nErrorID:=30433;  
				RETURN;
			END_IF
			IF _fMinPos <_fSetPos THEN
			   _bParamError:=TRUE; 
			   nErrorID:=30434;  
				RETURN;
			END_IF
		END_IF
	END_IF
END_IF

//最大速度、加速度,加加速度校验  归一化 速度 1.875  加速度 5.773  加加速度60.00   设置主轴最大速度

_fMaxVel:= ABS(stCamTableID.fMasterMaxVelo)*1.875;

IF (_fMaxVel>stSlaveAxis.stAxisParam.stDynamicDefault.fMaxVelocity)THEN
	_bParamError:=TRUE; 
     nErrorID:=30435;  
	 RETURN;
END_IF

IF (stCamTableID.nPointType=1)  THEN 
	_fMaxAcc:=0;
	_fMaxJec:=0;
	FOR _nSubIndex:=0 TO (stCamTableID.nElements-2)  DO
		 IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
		      _Dealt_X:=_astCamXYVA[_nSubIndex+1].fDx-_astCamXYVA[_nSubIndex].fDx;
	     ELSE
			 _Dealt_X:=_astCamXYVA[_nSubIndex].fDx-_astCamXYVA[_nSubIndex+1].fDx;
			 
		 END_IF
		 
	     _fMaxAcc_1:=5.733*stCamTableID.fMasterMaxVelo*stCamTableID.fMasterMaxVelo/_Dealt_X;
		 _fMaxJec_1:=60*stCamTableID.fMasterMaxVelo*stCamTableID.fMasterMaxVelo*stCamTableID.fMasterMaxVelo/(_Dealt_X*_Dealt_X);
		 IF _fMaxAcc_1>_fMaxAcc THEN
			 _fMaxAcc:=_fMaxAcc_1;
		 END_IF
		 IF _fMaxJec_1>_fMaxJec THEN
			 _fMaxJec:=_fMaxJec_1;
		 END_IF
		 IF (_Dealt_X<0)THEN
				 _bParamError:=TRUE; 
                 nErrorID:=30444; 
				 EXIT;
	     END_IF
	END_FOR
ELSE
	_fMaxAcc:=0;
	_fMaxJec:=0;
	FOR _nSubIndex:=0 TO (stCamTableID.nElements-2)  DO
			IF (_stCamXY.afPoint[_nSubIndex,1]>_fMaxPos)THEN 
				_fMaxPos:=_stCamXY.afPoint[_nSubIndex,1];
			END_IF
			IF (_stCamXY.afPoint[_nSubIndex,1]<_fMinPos)THEN 
				_fMinPos:=_stCamXY.afPoint[_nSubIndex,1];
			END_IF
			IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
		         _Dealt_X:=_stCamXY.afPoint[_nSubIndex+1,0]-_stCamXY.afPoint[_nSubIndex,0];
			ELSE
				_Dealt_X:=_stCamXY.afPoint[_nSubIndex,0]-_stCamXY.afPoint[_nSubIndex+1,0];
			END_IF
	     _fMaxAcc_1:=5.733*stCamTableID.fMasterMaxVelo*stCamTableID.fMasterMaxVelo/_Dealt_X;
		 _fMaxJec_1:=60*stCamTableID.fMasterMaxVelo*stCamTableID.fMasterMaxVelo*stCamTableID.fMasterMaxVelo/(_Dealt_X*_Dealt_X);
		 IF _fMaxAcc_1>_fMaxAcc THEN
			 _fMaxAcc:=_fMaxAcc_1;
		 END_IF
		 IF _fMaxJec_1>_fMaxJec THEN
			 _fMaxJec:=_fMaxJec_1;
		 END_IF
		 IF (_Dealt_X<0)THEN
				 _bParamError:=TRUE; 
                 nErrorID:=30444; 
				 EXIT;
	     END_IF
	END_FOR
END_IF

IF (_fMaxAcc>stSlaveAxis.stAxisParam.stDynamicDefault.fMaxAccelaration)THEN
	_bParamError:=TRUE; 
     nErrorID:=30436;  
	 RETURN;
END_IF

IF (_fMaxJec>stSlaveAxis.stAxisParam.stDynamicDefault.fMaxJerk)THEN
	_bParamError:=TRUE; 
     nErrorID:=30437;  
	 RETURN;
END_IF

_fFirsCyclePos:=stMasterAxis.stNcTOPLC.fActPos;



