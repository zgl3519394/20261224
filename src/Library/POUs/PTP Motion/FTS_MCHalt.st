// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/FTS_MCHalt
// === DECLARATION ===
// V2 Halt：接口与 FTS_MCHalt 相同
FUNCTION_BLOCK FTS_MCHalt
VAR_IN_OUT
	stAxis: ST_Axis;
END_VAR
VAR_INPUT
	bExecute: BOOL;
	fDeceleration: LREAL;
	fJerk: LREAL;
END_VAR
VAR_OUTPUT
	bDone: BOOL;
	bBusy: BOOL;
	bCommandAborted: BOOL;
	bError: BOOL;
	nErrorID: UDINT;
END_VAR
VAR
	_fbTrig: R_TRIG;
	_fbCh: FB_McCmdHandle;
	_stData: ST_McCmdData;
	_nState: INT;
	_nFailId: UDINT;
END_VAR

// === IMPLEMENTATION ===
IF _nState = 2 AND NOT bExecute THEN
	bDone := FALSE;
	bError := FALSE;
	nErrorID := 0;
	bCommandAborted := FALSE;
	_nState := 0;
END_IF
_fbTrig(CLK := bExecute);
IF _fbTrig.Q THEN
	bDone := FALSE;
	bError := FALSE;
	nErrorID := 0;
	bCommandAborted := FALSE;
	IF NOT stAxis.stAxisStatus.bEnabled OR stAxis.stAxisStatus.bStopping THEN
		_nFailId := GVL_Motion.cErrNotReady;
		A_Fail();
	ELSE
		_stData.eType := E_McCmdType.MCMD_HALT;
		_stData.fDec := ABS(fDeceleration);
		_stData.fJerk := ABS(fJerk);
		_stData.stLink.bActive := FALSE;
		IF _fbCh.M_Issue(stAxis := stAxis, stData := _stData) THEN
			bBusy := TRUE;
			_nState := 1;
			stAxis.stPLCTONC.eCommand := E_Command.COMMAND_HALT;
		ELSE
			_nFailId := _fbCh.nErrorId;
			A_Fail();
		END_IF
	END_IF
END_IF
IF _nState = 1 THEN
	_fbCh.M_Update();
	IF _fbCh.bDone THEN
		bDone := TRUE;
		bBusy := FALSE;
		_nState := 2;
		stAxis.stPLCTONC.eCommand := E_Command.COMMAND_IDLE;
	ELSIF _fbCh.bAborted THEN
		bCommandAborted := TRUE;
		bBusy := FALSE;
		_nState := 2;
	ELSIF _fbCh.bError THEN
		_nFailId := _fbCh.nErrorId;
		A_Fail();
	END_IF
END_IF
