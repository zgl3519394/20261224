// PATH: _root/Device/Plc Logic/Application/Library/POUs/Follow/FTS_FollowPosition
// === DECLARATION ===
FUNCTION_BLOCK FTS_FollowPosition
VAR_IN_OUT
	stAxis: ST_Axis;
END_VAR
VAR_INPUT
	bEnable: BOOL;
	fSetPosition: LREAL;
	fPosOffset: LREAL;
	///微米设置为1 ，毫米设置1000
	fSlaveScaling: LREAL := 1.0;
	///ms
	nCycleTime: UDINT := 1;
END_VAR
VAR_OUTPUT
	bBusy: BOOL;
	bError: BOOL;
	nErrorID: UDINT;
END_VAR
VAR
	_fCuPosition: LREAL;
	_fLastPosition: LREAL;
	///um/s
	_fVelo: LREAL;
END_VAR

// === IMPLEMENTATION ===
IF bEnable THEN 
	_fCuPosition:=fSetPosition*fSlaveScaling+fPosOffset;
	_fVelo:=1000*ABS(_fCuPosition-_fLastPosition)/nCycleTime;
	stAxis.stNcTOPLC.fActPos:=_fCuPosition;
	stAxis.stNcTOPLC.fActVelo:=_fVelo;

    bBusy:=TRUE;
    bError:=FALSE;
	nErrorID:=0;
	_fLastPosition:=fSetPosition;
ELSE
	bBusy:=FALSE;
    bError:=FALSE;
	nErrorID:=0;
END_IF
