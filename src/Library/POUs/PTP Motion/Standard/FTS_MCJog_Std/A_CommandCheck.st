// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Standard/FTS_MCJog_Std/A_CommandCheck
// === IMPLEMENTATION ===

IF bJogForward  AND bJogBackward THEN 
	_nStep:=0;
	RETURN;
ELSE
	
	IF bJogForward AND (_eCommand=E_Command.COMMAND_IDLE) AND  NOT _bSegDone  THEN
   
		IF (stAxis.stPLCTONC.eCommand=E_Command.COMMAND_IDLE)THEN
		   _bSegDone:=FALSE;
		   _bPathCalDone:=FALSE;
		   _nStep:=10;
		  _eCommand:=E_Command.COMMAND_JOGFORWARD;
	   ELSE
		   _nStep:=100;
		   //bError:=TRUE;
		   nErrorID:=30084;
		   RETURN;
	   END_IF 
	   
		IF (NOT stAxis.stAxisStatus.bEnabled) OR stAxis.stAxisStatus.bError OR stAxis.stAxisStatus.bStopping THEN 
			_nStep:=100;
			//bError:=TRUE;
			nErrorID:=30083;
			RETURN;
		END_IF
	END_IF
	IF bJogBackward AND (_eCommand=E_Command.COMMAND_IDLE)AND  NOT _bSegDone  THEN 
	   
	   IF (stAxis.stPLCTONC.eCommand=E_Command.COMMAND_IDLE)THEN
		_bSegDone:=FALSE;
		_bPathCalDone:=FALSE;
		_nStep:=10;
		_eCommand:=E_Command.COMMAND_JOGBACKWARD;
	   ELSE
		   _nStep:=100;
		   //bError:=TRUE;
		   nErrorID:=30084;
		   RETURN;
	   END_IF 
	   
	   IF (NOT stAxis.stAxisStatus.bEnabled) OR stAxis.stAxisStatus.bError THEN 
			_nStep:=100;
			//bError:=TRUE;
			nErrorID:=30083;
			RETURN;
		END_IF
	END_IF
	
END_IF

//command aborted  

IF ((stAxis.stPLCTONC.eCommand<>E_Command.COMMAND_JOGFORWARD)AND (stAxis.stPLCTONC.eCommand<>E_Command.COMMAND_JOGBACKWARD))  
     AND (_nStep<>0)AND(_eCommand<>E_Command.COMMAND_IDLE)AND (stAxis.stPLCTONC.eCommand<>E_Command.COMMAND_IDLE)THEN 
	_nStep:=110;
END_IF

//disEnable 

_fbEnbleTrig(CLK:=stAxis.stAxisStatus.bEnabled, Q=> );
IF _fbEnbleTrig.Q THEN 
	bCommandAborted:=TRUE;
	IF (_nStep=0) THEN 
			bBusy:=FALSE;
			bDone:=FALSE;
			_nStep:=0; 
			
	ELSE
		//_nStep:=70;   //规划
		_nStep:=90;     //不规划
	END_IF
	 
END_IF
