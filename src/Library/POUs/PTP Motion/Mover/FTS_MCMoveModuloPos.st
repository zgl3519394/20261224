// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Mover/FTS_MCMoveModuloPos
// === DECLARATION ===
// V2 取模定位（环形）：接口与 FTS_MCMoveModuloPos 相同；非环形 road 上按绝对定位处理
FUNCTION_BLOCK FTS_MCMoveModuloPos
VAR_IN_OUT
	stAxis: ST_Axis;
END_VAR
VAR_INPUT
	bExecute: BOOL;
	bContinuousUpdate: BOOL;
	bCollsionNotValid: BOOL := FALSE;
	fPosition: LREAL;
	fVelocity: LREAL;
	fAcceleration: LREAL;
	fDeceleration: LREAL;
	fJerk: LREAL;
	fGap: LREAL;
	eDirection: E_Direction := E_Direction.DIRECTION_POSITIVE;
	eBufferMode: E_MCBufferMode := E_MCBufferMode.ABORTING;
END_VAR
VAR_OUTPUT
	bDone: BOOL;
	bBusy: BOOL;
	bActive: BOOL;
	bCommandAborted: BOOL;
	bError: BOOL;
	nErrorId: UDINT;
END_VAR
VAR
	_fbTrig: R_TRIG;
	_fbCh: FB_McCmdHandle;
	_stData: ST_McCmdData;
	_nState: INT;
	_nFailId: UDINT;
	_fLastPos: LREAL;
	_fLastVel: LREAL;
END_VAR

// === IMPLEMENTATION ===
IF _nState = 2 AND NOT bExecute THEN
	bDone := FALSE;
	bError := FALSE;
	nErrorId := 0;
	bCommandAborted := FALSE;
	_nState := 0;
END_IF
_fbTrig(CLK := bExecute);
IF _fbTrig.Q THEN
	bDone := FALSE;
	bError := FALSE;
	nErrorId := 0;
	bCommandAborted := FALSE;
	bActive := FALSE;
	IF NOT stAxis.stAxisStatus.bEnabled OR stAxis.stAxisStatus.bError OR stAxis.stAxisStatus.bStopping THEN
		_nFailId := GVL_Motion.cErrNotReady;
		A_Fail();
	ELSE
		A_Compose();
		IF _fbCh.M_Issue(stAxis := stAxis, stData := _stData) THEN
			bBusy := TRUE;
			_nState := 1;
			stAxis.stPLCTONC.eCommand := E_Command.COMMAND_MODULOPOS;
			stAxis.stPLCTONC.fTargetPos := fPosition;
		ELSE
			_nFailId := _fbCh.nErrorId;
			A_Fail();
		END_IF
	END_IF
END_IF
IF _nState = 1 THEN
	IF bContinuousUpdate AND (fPosition <> _fLastPos OR fVelocity <> _fLastVel) THEN
		A_Compose();
		_fbCh.M_Issue(stAxis := stAxis, stData := _stData);
	END_IF
	_fbCh.M_Update();
	bActive := _fbCh.bActive;
	IF _fbCh.bDone THEN
		bDone := TRUE;
		bBusy := FALSE;
		bActive := FALSE;
		_nState := 2;
		stAxis.stPLCTONC.eCommand := E_Command.COMMAND_IDLE;
	ELSIF _fbCh.bAborted THEN
		bCommandAborted := TRUE;
		bBusy := FALSE;
		bActive := FALSE;
		_nState := 2;
	ELSIF _fbCh.bError THEN
		_nFailId := _fbCh.nErrorId;
		A_Fail();
	END_IF
END_IF
