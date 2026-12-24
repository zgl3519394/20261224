// PATH: _root/Device/Plc Logic/Application/Library/POUs/Gearing/FTS_GearInPos_V2/A_StopPathGeneration
// === IMPLEMENTATION ===
	
_fPostion:=0.5*stSlaveAxis.stNcTOPLC.fActVelo*stSlaveAxis.stNcTOPLC.fActVelo/_fDec;
IF stSlaveAxis.stAxisStatus.bPositiveDirection THEN
	 stSlaveAxis.stPLCTONC.stEndPosition.fPosition:=_fPostion+stSlaveAxis.stNcTOPLC.fActPos;
ELSE
	stSlaveAxis.stPLCTONC.stEndPosition.fPosition:=stSlaveAxis.stNcTOPLC.fActPos-_fPostion;
END_IF


stSlaveAxis.stPLCTONC.fTargetVelocity:=stSlaveAxis.stNcTOPLC.fActVelo;
stSlaveAxis.stPLCTONC.stEndPosition.fVelocity:=0;
stSlaveAxis.stPLCTONC.stEndPosition.fAccleration:=_fDec;
stSlaveAxis.stPLCTONC.stEndPosition.fDeceleration:=_fDec;
