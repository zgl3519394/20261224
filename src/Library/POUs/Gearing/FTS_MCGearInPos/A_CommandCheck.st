// PATH: _root/Device/Plc Logic/Application/Library/POUs/Gearing/FTS_MCGearInPos/A_CommandCheck
// === IMPLEMENTATION ===

//注意优先级，最下面优先级最高
_fbTrig(CLK:=bExecute, Q=> );
IF _fbTrig.Q  AND (_nStep=0)THEN
	_nStep:=10;
	_bPathCalDone:=FALSE;
	IF (NOT stSlaveAxis.stAxisStatus.bEnabled) OR stSlaveAxis.stAxisStatus.bError OR  stSlaveAxis.stAxisStatus.bStopping  THEN 
		_nStep:=100;
	//	bError:=TRUE;
		nErrorId:=30384;
		RETURN;
	END_IF
	IF stMasterAxis.stAxisStatus.bError THEN
		_nStep:=0;
	//	bError:=TRUE;
		nErrorId:=30385;
		RETURN;
	END_IF
END_IF

//gearout 解除耦合,按当前速度运动到目标位置，带防碰撞功能

IF (stSlaveAxis.stPLCTONC.eCommand=E_Command.COMMAND_GEAROUT) AND (_nStep<>0)AND(_eCommand=E_Command.COMMAND_GEARINPOS)THEN 
	_nStep:=50;
END_IF      
//command aborted    stop and halt

IF ((stSlaveAxis.stPLCTONC.eCommand=E_Command.COMMAND_STOP)OR((stSlaveAxis.stPLCTONC.eCommand=E_Command.COMMAND_HALT))) 
      AND (_nStep<>0)AND(_eCommand=E_Command.COMMAND_GEARINPOS)THEN 
	_nStep:=110;
END_IF


// disEnable
_fbEnbleTrig(CLK:=stSlaveAxis.stAxisStatus.bEnabled  , Q=> );
IF _fbEnbleTrig.Q  THEN 
	
	//bCommandAborted:=TRUE;
	IF (_nStep=0)THEN
		bBusy:=FALSE;
	    bStartSync:=FALSE;
	    bInSync:=FALSE;
		//stSlaveAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
	ELSE
       _nStep:=80;
    END_IF 	
END_IF


