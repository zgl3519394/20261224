// PATH: _root/Device/Plc Logic/Application/Library/POUs/Gearing/FTS_MCGearIn/A_CommandCheck
// === IMPLEMENTATION ===

_fbTrig(CLK:=bExecute , Q=> );
IF _fbTrig.Q THEN
	_nStep:=10;
	A_Init();
	IF (NOT stSlaveAxis.stAxisStatus.bEnabled) OR stSlaveAxis.stAxisStatus.bError  OR stSlaveAxis.stAxisStatus.bStopping THEN 
		_nStep:=100;
		//bError:=TRUE;
		nErrorID:=30374;
		RETURN;
	END_IF
	IF stMasterAxis.stAxisStatus.bError THEN
		_nStep:=100;
		//bError:=TRUE;
		nErrorID:=30375;
		RETURN;
	END_IF
END_IF

//gearout

IF (stSlaveAxis.stPLCTONC.eCommand=E_Command.COMMAND_GEAROUT) AND (_nStep<>0)AND(_eCommand=E_Command.COMMAND_GEARIN)THEN 
	_nStep:=50;
END_IF      
//command aborted    stop and halt

IF ((stSlaveAxis.stPLCTONC.eCommand=E_Command.COMMAND_STOP)OR((stSlaveAxis.stPLCTONC.eCommand=E_Command.COMMAND_HALT))) 
      AND (_nStep<>0)AND(_eCommand=E_Command.COMMAND_GEARIN)THEN 
	_nStep:=110;
END_IF

//disenable
_fbEnbleTrig(CLK:=stSlaveAxis.stAxisStatus.bEnabled , Q=> );
IF _fbEnbleTrig.Q   THEN 
	
	IF (_nStep=0)THEN
		bBusy:=FALSE;
		bInGear:=FALSE;
		bActive:=FALSE;
	   // _nStep:=0;	
		//stSlaveAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
	ELSE
      _nStep:=50;
    END_IF 	
END_IF
