// PATH: _root/Device/Plc Logic/Application/Library/POUs/CAM/FTS_MCCamOut
// === DECLARATION ===
FUNCTION_BLOCK FTS_MCCamOut
VAR_IN_OUT
	stSlaveAxis: ST_Axis;
END_VAR
VAR_INPUT
	bExecute: BOOL;
END_VAR
VAR_OUTPUT
	bBusy: BOOL;
	bDone: BOOL;
	bError: BOOL;
	nErrorId: UDINT;
END_VAR
VAR
	_nStep: INT;
	_fbTrig: R_TRIG;
	_fbDoneTon: TON;
END_VAR
VAR CONSTANT
	tcDoneTime: TIME := TIME#100ms;
	tcWaitTime: TIME := TIME#16m40s0ms;
END_VAR

// === IMPLEMENTATION ===
_fbTrig(CLK:=bExecute , Q=> );
IF _fbTrig.Q AND (_nStep=0) THEN
	_nStep:=10;
END_IF


CASE _nStep  OF 
	0:
	    IF NOT bExecute THEN 
		   bError:=FALSE;
		   nErrorId:=0;
		   bDone:=FALSE;
	    END_IF
	    RETURN ;
		
    10:
	    
	    bBusy:=TRUE;
		bDone:=FALSE;
		bError:=FALSE;
		nErrorId:=0;
	
		stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_CAMOUT;  //03.11
		_nStep:=20;
		
	20:
	    bBusy:=FALSE;
	    bDone:=TRUE;
	    IF NOT stSlaveAxis.stAxisStatus.bSynchronizedMotion  THEN 
		   stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;  //03.11
		END_IF
		IF bExecute  THEN 
			_nStep:=0;
		ELSE
			_nStep:=30;
		END_IF
    30:
	    
	    bDone:=FALSE;
		_nStep:=0;

	100:
	     bBusy:=FALSE;
	     bError:=TRUE;
	     stSlaveAxis.stAxisStatus.bError:=TRUE;
	     _nStep:=0;
	
	
  
END_CASE
