// PATH: _root/Device/Plc Logic/Application/Library/POUs/Torque Control/FTS_MCTorqueControl/A_CommandCheck
// === IMPLEMENTATION ===
_fbTrig(CLK:=bExecute , Q=> );
IF _fbTrig.Q AND stAxis.stAxisStatus.bEnabled AND (_nStep=0) AND (stAxis.stNcTOPLC.nOpModeDWord=1)  THEN
	_nStep:=10;
END_IF

       
IF stAxis.stAxisStatus.bStopping  AND (_nStep<>0)THEN
		bCommandAborted:=TRUE;
		bBusy:=FALSE;
		bActive:=FALSE;
	    _nStep:=0;	
		 _fbTon(IN:=FALSE, PT:=tcWaitTime  , Q=> , ET=> );
		 stAxis.stAxisStatus.bContinuousMotion:=FALSE;
END_IF
	

_fbEnbleTrig(CLK:=NOT stAxis.stAxisStatus.bEnabled , Q=> );
IF _fbEnbleTrig.Q THEN 
	
	bCommandAborted:=TRUE;
    bBusy:=FALSE;
	bActive:=FALSE;
	_fbTon(IN:=FALSE, PT:=tcWaitTime  , Q=> , ET=> );
    _nStep:=0;	
	stAxis.stAxisStatus.bContinuousMotion:=FALSE;
END_IF
