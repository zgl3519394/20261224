// PATH: _root/Device/Plc Logic/Application/Library/POUs/Torque Control/FTS_MCTorqueControl
// === DECLARATION ===
FUNCTION_BLOCK FTS_MCTorqueControl
VAR_IN_OUT
	stAxis: ST_Axis;
END_VAR
VAR_INPUT
	bExecute: BOOL;
	///额定扭矩百分比  0.1%
	fTorque: LREAL;
	///转矩斜率  0.1%/s
	fTorqueRamp: LREAL;
	///最大速度
	fVelocity: LREAL;
END_VAR
VAR_OUTPUT
	bInTorque: BOOL;
	bBusy: BOOL;
	bActive: BOOL;
	bCommandAborted: BOOL;
	bError: BOOL;
	nErrorId: UDINT;
END_VAR
VAR
	_nStep: INT;
	_nCounter: UDINT;
	_fTorque: LREAL;
	_fTorqueBase: LREAL;
	_fActTorque: LREAL;
	_fTorqueRamp: LREAL;
	_fbTrig: R_TRIG;
	_fbEnbleTrig: R_TRIG;
	_fbTon: TON;
	_fbFilterTon: TON;
	_fbDoneTon: TON;
END_VAR
VAR CONSTANT
	tcDoneTime: TIME := TIME#100ms;
	tcWaitTime: TIME := TIME#2m0s0ms;
	tcFilterTime: TIME := TIME#500ms;
	fDealtTorque: LREAL := 0.2;
	fCyclcleTime: LREAL := 0.001;
END_VAR

// === IMPLEMENTATION ===
A_Measure();

A_CommandCheck();


CASE _nStep OF
	0:(* check axis satus*)
	    IF NOT bExecute THEN
			bInTorque:=FALSE;
			bError:=FALSE;
		    nErrorId:=0;
		    bCommandAborted:=FALSE;
		END_IF
		_fbTon(IN:=FALSE, PT:=tcWaitTime  , Q=> , ET=> );
		_fbFilterTon(IN:=FALSE, PT:=tcFilterTime  , Q=> , ET=> );
		_fbDoneTon(IN:=FALSE, PT:=tcDoneTime , Q=> , ET=> );
	    RETURN;
   10:
		  bBusy:=TRUE;
		  bError:=FALSE;
		  nErrorID:=0;
		  bCommandAborted:=FALSE;
		  bInTorque:=FALSE;
		  bActive:=FALSE;
		  _nCounter:=0;
		  _fActTorque:=0;
		  _fbTon(IN:=FALSE, PT:=tcWaitTime  , Q=> , ET=> );
		  _fbFilterTon(IN:=FALSE, PT:=tcFilterTime  , Q=> , ET=> );
		  _fbDoneTon(IN:=FALSE, PT:=tcDoneTime , Q=> , ET=> );
		  _fTorqueBase:=stAxis.stCodToNCParam.fActualTorque*10;
		  stAxis.stAxisStatus.bContinuousMotion:=TRUE;
		  _nStep:=_nStep+10;
		  
	20:
	     bActive:=TRUE;
	     
		 _nCounter:=_nCounter+1;
		 // 斜率为0阶跃指令
		 IF (fTorqueRamp=0)THEN 
			   stAxis.stNcTOPLC.fSetTorque:=_fTorque;
			  _fActTorque:=_fTorque;
		 ELSE
			 IF (_fTorque>=0)THEN 
			     stAxis.stNcTOPLC.fSetTorque:=_fTorqueBase+_fTorqueRamp*fCyclcleTime*_nCounter;
			 ELSE
				 stAxis.stNcTOPLC.fSetTorque:=_fTorqueBase-_fTorqueRamp*fCyclcleTime*_nCounter;
			 END_IF 
			 _fActTorque:=stAxis.stNcTOPLC.fSetTorque;
		 END_IF
		 
		// stAxis.stAxisStatus.eMotionState:=E_MCAxisStates.MC_AXISSTATE_CONTINOUSMOTION;
		// IF ((ABS(_fTorque-_fActTorque)<=fDealtTorque)OR (ABS(_fTorque-stAxis.stCodToNCParam.fActualTorque)<=fDealtTorque)) THEN    //test 
		_fbFilterTon(IN:=(ABS(_fTorque-stAxis.stCodToNCParam.fActualTorque)<=fDealtTorque*ABS(_fTorque)) , PT:= tcFilterTime, Q=> , ET=> );
		IF _fbFilterTon.Q THEN 
			 bBusy:=FALSE;
		     bActive:=FALSE; 
			 bInTorque:=TRUE;
			 _nStep:=30;
			 _fbFilterTon(IN:=FALSE, PT:=tcFilterTime  , Q=> , ET=> );
		     //stAxis.stAxisStatus.eMotionState:=E_MCAxisStates.MC_AXISSTATE_STANDSTILL;
		 END_IF
		 _fbTon(IN:=TRUE, PT:=tcWaitTime  , Q=> , ET=> );
		 IF _fbTon.Q THEN 
			 _nStep:=100;
			 nErrorID:=30786;
			 _fbTon(IN:=FALSE, PT:=tcWaitTime  , Q=> , ET=> );
		 END_IF
		 (*IF(stAxis.stCodToNCParam.fActualVel>fVelocity) THEN
			  _nStep:=100;
			 nErrorID:=16#7228;
		 END_IF*)
         A_PosUpdate();
	30:
	     _fbDoneTon(IN:=TRUE, PT:=tcDoneTime , Q=> , ET=> );
         IF _fbDoneTon.Q THEN
		    bInTorque:=FALSE;
		    _fbDoneTon(IN:=FALSE, PT:=tcDoneTime , Q=> , ET=> );
		    _nStep:=0;
			stAxis.stAxisStatus.bContinuousMotion:=FALSE;
	     END_IF
	     A_PosUpdate();
	
	100:
		 bBusy:=FALSE;
	     bError:=TRUE;
	     bActive:=FALSE;
	 
	     stAxis.stAxisStatus.bError:=TRUE;
		 stAxis.stAxisStatus.bContinuousMotion:=FALSE;
	     _nStep:=0; 
		  
END_CASE

