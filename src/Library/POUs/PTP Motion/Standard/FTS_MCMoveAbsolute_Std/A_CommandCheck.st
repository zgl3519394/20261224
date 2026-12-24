// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Standard/FTS_MCMoveAbsolute_Std/A_CommandCheck
// === IMPLEMENTATION ===

//注意优先级，最下面优先级最高
//
_fbTrig(CLK:=bExecute , Q=> );
IF _fbTrig.Q  THEN
	IF (NOT stAxis.stAxisStatus.bEnabled) OR stAxis.stAxisStatus.bError OR stAxis.stAxisStatus.bStopping THEN 
		_nStep:=100;
		//bError:=TRUE;
		nErrorID:=30073;
		RETURN;
	END_IF 
	
	_nStep:=5;
	//_bCounterTriger:=TRUE;
	_nCycleCount:=0;
END_IF

//command aborted  

IF (stAxis.stPLCTONC.eCommand<>E_Command.COMMAND_ABSOLUTE) AND (_nStep<>0)AND(_eCommand=E_Command.COMMAND_ABSOLUTE)THEN 
	_nStep:=110;
END_IF


//disEnable 
_fbEnbleTrig(CLK:=stAxis.stAxisStatus.bEnabled, Q=> );
IF _fbEnbleTrig.Q THEN 

	IF (_nStep=0) THEN 
		    
			bBusy:=FALSE;
			bDone:=FALSE;
			bActive:=FALSE;
		
			_stPathRef.aExecutablePath:=_aNoPath;
			//_bCounterTriger:=FALSE;
			_nCycleCount:=0;
			
	ELSE
		//_nStep:=50;   //规划
		_nStep:=70;     //不规划
	END_IF
	 
END_IF
