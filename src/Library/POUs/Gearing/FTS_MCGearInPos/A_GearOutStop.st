// PATH: _root/Device/Plc Logic/Application/Library/POUs/Gearing/FTS_MCGearInPos/A_GearOutStop
// === IMPLEMENTATION ===
_fSetVelo:=FTS_LTrunc(stSlaveAxis.stNcTOPLC.fActVelo);
(*IF (_fSetVelo<=0)THEN 
	_fSetVelo:=stSlaveAxis.stAxisParam.stDynamicDefault.fDefaultVelocity;
END_IF*)
_fbMCMoveAbsolute(
	stAxis:= stSlaveAxis, 
	bExecute:=_bAbsExecute, 
	bContinuousUpdate:= , 
	bCollsionNotValid:=bCollsionNotValid , 
	fPosition:=_fSetPos , 
	fVelocity:=_fSetVelo, 
	fAcceleration:=_fAcc , 
	fDeceleration:=_fAcc , 
	fJerk:= , 
	fGap:=fGap , 
	//eDirection:=eDirection , 
	bDone=> , 
	bBusy=> , 
	bActive=> , 
	bCommandAborted=> , 
	bError=> , 
	nErrorId=> );
