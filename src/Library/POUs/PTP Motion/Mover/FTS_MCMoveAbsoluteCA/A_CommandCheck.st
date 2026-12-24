// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Mover/FTS_MCMoveAbsoluteCA/A_CommandCheck
// === IMPLEMENTATION ===
//注意优先级，最下面优先级最高

_fbTrig(CLK:=bExecute , Q=> );
IF _fbTrig.Q  THEN
	IF (NOT stAxis.stAxisStatus.bEnabled) OR stAxis.stAxisStatus.bError OR stAxis.stAxisStatus.bStopping THEN 
		_nStep:=100;
		//bError:=TRUE;
		nErrorID:=29673;
		RETURN;
	END_IF 
	(*IF(_fLastParam_Pos=fPosition) AND (_fLastParam_Vel=fVelocity) AND (_fLastGap=fGap)  THEN   //指令过滤  12.26增加gap判断
		;
	ELSE
		
		_stLastCmdExeParam.eCommand:=stAxis.stPLCTONC.eCommand;
		_stLastCmdExeParam.ePlanningMode:=stAxis.stPLCTONC.ePlanningMode;
		_stLastCmdExeParam.fTargetVelocity:=stAxis.stPLCTONC.fTargetVelocity;
		_stLastCmdExeParam.stStartPosition:=stAxis.stPLCTONC.stStartPosition;
		_stLastCmdExeParam.stEndPosition:=stAxis.stPLCTONC.stEndPosition;
		_nStep:=5;
	   // _bCounterTriger:=TRUE;
	    _nCycleCount:=0;
		
	END_IF*)// 03.25
	_stLastCmdExeParam.eCommand:=stAxis.stPLCTONC.eCommand;
		_stLastCmdExeParam.ePlanningMode:=stAxis.stPLCTONC.ePlanningMode;
		_stLastCmdExeParam.fTargetVelocity:=stAxis.stPLCTONC.fTargetVelocity;
		_stLastCmdExeParam.stStartPosition:=stAxis.stPLCTONC.stStartPosition;
		_stLastCmdExeParam.stEndPosition:=stAxis.stPLCTONC.stEndPosition;
		_nStep:=5;
	   // _bCounterTriger:=TRUE;
	    _nCycleCount:=0;
END_IF

//command aborted  

IF (stAxis.stPLCTONC.eCommand<>E_Command.COMMAND_ABSOLUTE) AND (_nStep<>0)AND(_eCommand=E_Command.COMMAND_ABSOLUTE)THEN 
	_nStep:=110;
END_IF

// 前动子异常
_fbPreMoveErrTrig(CLK:=_pPremover^.stAxisStatus.bError AND (_fRealDis<=(_fGap+0.5*_pPremover^.stAxisParam.fClampLength))   , Q=> );
IF _fbPreMoveErrTrig.Q THEN 
	IF (_nStep=0) THEN  
			bBusy:=FALSE;
			bDone:=FALSE;
			bActive:=FALSE;
			_nStep:=0; 
			_stPathRef.aExecutablePath:=_aNoPath;
			//_bCounterTriger:=FALSE;
			_nCycleCount:=0;
			stAxis.stAxisStatus.bMoving:=FALSE;
			_bTargetDiff:=FALSE;
			_fLastParam_Pos:=0;
            _fLastParam_Vel:=0;
			_fLastGap:=0;
			stAxis.stAxisStatus.bDiscreteMotion:=FALSE;
			_bCollisionChecked:=FALSE;
	ELSE
		_nStep:=70;
	END_IF
	 
END_IF


//disEnable 
_fbEnbleTrig(CLK:=stAxis.stAxisStatus.bEnabled , Q=> );
IF _fbEnbleTrig.Q THEN 
	//bCommandAborted:=TRUE;
	IF (_nStep=0) THEN 
			bBusy:=FALSE;
			bDone:=FALSE;
			bActive:=FALSE;
			_stPathRef.aExecutablePath:=_aNoPath;
			_nCycleCount:=0;
			_bTargetDiff:=FALSE;
			_fLastParam_Pos:=0;
            _fLastParam_Vel:=0;
			_fLastGap:=0;
			_bCollisionChecked:=FALSE;
			
	ELSE
		//_nStep:=70;
		_nStep:=90;
	END_IF
	 
END_IF










