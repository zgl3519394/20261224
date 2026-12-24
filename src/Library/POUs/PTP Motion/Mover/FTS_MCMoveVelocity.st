// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Mover/FTS_MCMoveVelocity
// === DECLARATION ===
// V2 速度模式：接口与 FTS_MCMoveVelocity 相同。eDirection 为 road 本地方向
FUNCTION_BLOCK FTS_MCMoveVelocity
VAR_IN_OUT
	stAxis: ST_Axis;
END_VAR
VAR_INPUT
	bExecute: BOOL;
	bCollsionNotValid: BOOL := FALSE;
	fVelocity: LREAL;
	fAcceleration: LREAL;
	fDeceleration: LREAL;
	fJerk: LREAL;
	fGap: LREAL;
	eDirection: E_Direction;
	eBufferMode: E_MCBufferMode := E_MCBufferMode.ABORTING;
END_VAR
VAR_OUTPUT
	bInVelocity: BOOL;
	bActive: BOOL;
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
	bInVelocity := FALSE;
	bError := FALSE;
	nErrorID := 0;
	bCommandAborted := FALSE;
	_nState := 0;
END_IF
_fbTrig(CLK := bExecute);
IF _fbTrig.Q THEN
	bInVelocity := FALSE;
	bError := FALSE;
	nErrorID := 0;
	bCommandAborted := FALSE;
	bActive := FALSE;
	IF NOT stAxis.stAxisStatus.bEnabled OR stAxis.stAxisStatus.bError OR stAxis.stAxisStatus.bStopping THEN
		_nFailId := GVL_Motion.cErrNotReady;
		A_Fail();
	ELSE
		_stData.eType := E_McCmdType.MCMD_VELOCITY;
		_stData.bRelative := FALSE;
		_stData.bModulo := FALSE;
		IF eDirection = E_Direction.DIRECTION_NEGATIVE THEN
			_stData.nDirection := -1;
		ELSE
			_stData.nDirection := 1;
		END_IF
		_stData.nTargetRoad := 0;
		_stData.fVelocity := ABS(fVelocity);
		_stData.fAcc := ABS(fAcceleration);
		_stData.fDec := ABS(fDeceleration);
		_stData.fJerk := ABS(fJerk);
		_stData.fGap := ABS(fGap);
		_stData.bNoCollision := bCollsionNotValid;
		_stData.stLink.bActive := FALSE;
		IF _fbCh.M_Issue(stAxis := stAxis, stData := _stData) THEN
			bBusy := TRUE;
			_nState := 1;
			stAxis.stPLCTONC.eCommand := E_Command.COMMAND_MOVEVELOCITY;
			stAxis.stPLCTONC.fTargetVelocity := ABS(fVelocity);
		ELSE
			_nFailId := _fbCh.nErrorId;
			A_Fail();
		END_IF
	END_IF
END_IF
IF _nState = 1 THEN
	_fbCh.M_Update();
	bActive := _fbCh.bActive;
	bInVelocity := _fbCh.bInVelocity;
	IF _fbCh.bAborted OR _fbCh.bDone THEN
		bCommandAborted := TRUE;
		bInVelocity := FALSE;
		bBusy := FALSE;
		bActive := FALSE;
		_nState := 2;
	ELSIF _fbCh.bError THEN
		_nFailId := _fbCh.nErrorId;
		A_Fail();
	END_IF
END_IF
