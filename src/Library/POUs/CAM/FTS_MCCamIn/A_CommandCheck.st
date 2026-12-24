// PATH: _root/Device/Plc Logic/Application/Library/POUs/CAM/FTS_MCCamIn/A_CommandCheck
// === IMPLEMENTATION ===
(*_fbTrig(CLK:=bExecute , Q=> );
IF _fbTrig.Q AND (_nStep=0)  THEN
	_nStep:=10;
	IF (NOT stSlaveAxis.stAxisStatus.bEnabled) OR stSlaveAxis.stAxisStatus.bError THEN 
		_nStep:=100;
		bError:=TRUE;
		nErrorID:=30424;
		RETURN;
	END_IF
	IF stMasterAxis.stAxisStatus.bError THEN
		_nStep:=0;
		bError:=TRUE;
		nErrorID:=30425;
		RETURN;
	END_IF

END_IF

_fbCamOutFtrig(CLK:=stSlaveAxis.stAxisStatus.bSynchronizedMotion , Q=> );
IF _fbCamOutFtrig.Q  AND (_nStep<>0) AND (stSlaveAxis.stPLCTONC.eCommand=E_Command.COMMAND_CAMIN)THEN          
	bCommandAborted:=TRUE;
	_nStep:=40;	
	
END_IF

IF stSlaveAxis.stAxisStatus.bStopping AND (_nStep<>0)THEN
		bCommandAborted:=TRUE;
		bBusy:=FALSE;
		bEndOfProfile:=FALSE;
		bInSync:=FALSE;
		bActive:=FALSE;
	    _nStep:=0;
        _bPathCalDone:=FALSE;
		stSlaveAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
		stSlaveAxis.stAxisStatus.bMoving:=FALSE;
		A_CamOutStop();
END_IF	

_fbEnbleTrig(CLK:=NOT stSlaveAxis.stAxisStatus.bEnabled , Q=> );
IF _fbEnbleTrig.Q  AND (_nStep<>0) THEN 
	
	bCommandAborted:=TRUE;
	IF (_nStep=0)THEN
		bBusy:=FALSE;
		bEndOfProfile:=FALSE;
		bInSync:=FALSE;
		bActive:=FALSE;
	    _nStep:=0;
       _bPathCalDone:=FALSE;
		stSlaveAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
	ELSE
      _nStep:=80;
    END_IF 	
END_IF*)

_fbTrig(CLK:=bExecute , Q=> );
IF _fbTrig.Q AND (_nStep=0)  THEN
	_nStep:=10;
	IF (NOT stSlaveAxis.stAxisStatus.bEnabled) OR stSlaveAxis.stAxisStatus.bError OR stSlaveAxis.stAxisStatus.bStopping THEN 
		_nStep:=100;
		//bError:=TRUE;
		nErrorID:=30424;
		RETURN;
	END_IF
	IF stMasterAxis.stAxisStatus.bError THEN
		_nStep:=0;
		//bError:=TRUE;
		nErrorID:=30425;
		RETURN;
	END_IF

END_IF

//camout

IF (stSlaveAxis.stPLCTONC.eCommand=E_Command.COMMAND_CAMOUT) AND (_nStep<>0)AND(_eCommand=E_Command.COMMAND_CAMIN)THEN 
	_nStep:=40;
END_IF 


//command aborted    stop and halt

IF ((stSlaveAxis.stPLCTONC.eCommand=E_Command.COMMAND_STOP)OR((stSlaveAxis.stPLCTONC.eCommand=E_Command.COMMAND_HALT))) 
      AND (_nStep<>0)AND(_eCommand=E_Command.COMMAND_CAMIN)THEN 
	_nStep:=110;
END_IF


 

_fbEnbleTrig(CLK:=stSlaveAxis.stAxisStatus.bEnabled , Q=> );
IF _fbEnbleTrig.Q   THEN 
	//bCommandAborted:=TRUE;
	IF (_nStep=0)THEN
		bBusy:=FALSE;
		bEndOfProfile:=FALSE;
		bInSync:=FALSE;
		bActive:=FALSE;
       _bPathCalDone:=FALSE;
		//stSlaveAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
	ELSE
      _nStep:=80;
    END_IF 	
END_IF
