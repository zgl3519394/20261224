// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Standard/FTS_MCMoveVelocity_Std/A_CommandCheck
// === IMPLEMENTATION ===

//注意优先级，最下面优先级最高

_fbTrig(CLK:=bExecute , Q=> );
IF _fbTrig.Q AND stAxis.stAxisStatus.bEnabled THEN
	IF (NOT stAxis.stAxisStatus.bEnabled) OR stAxis.stAxisStatus.bError OR stAxis.stAxisStatus.bStopping THEN 
		_nStep:=100;
		//bError:=TRUE;
		nErrorID:=30103;
		RETURN;
	END_IF
	_nStep:=10;

END_IF

//command aborted   /12/1
IF (stAxis.stPLCTONC.eCommand<>E_Command.COMMAND_MOVEVELOCITY) AND (_nStep<>0)AND(_eCommand=E_Command.COMMAND_MOVEVELOCITY)THEN 
	_nStep:=110; 
END_IF


// disEnable
_fbEnbleTrig(CLK:=stAxis.stAxisStatus.bEnabled, Q=> );
IF _fbEnbleTrig.Q THEN 

	IF (_nStep=0)THEN
		bBusy:=FALSE;
	    bInVelocity:=FALSE;
	    bActive:=FALSE;
	    //_nStep:=0; 
	    stAxis.stAxisStatus.bConstantVelocity:=FALSE;

	ELSE
		//_nStep:=40;    //规划
		_nStep:=60;      //不规划
	END_IF
	
END_IF
