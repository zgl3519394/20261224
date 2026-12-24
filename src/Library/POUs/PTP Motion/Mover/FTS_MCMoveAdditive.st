// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Mover/FTS_MCMoveAdditive
// === DECLARATION ===
// V2 叠加定位：接口与 FTS_MCMoveAdditive 相同（距离按 road 本地方向，叠加在上一条位置指令目标上）
FUNCTION_BLOCK FTS_MCMoveAdditive
VAR_IN_OUT
	stAxis: ST_Axis;
END_VAR
VAR_INPUT
	bExecute: BOOL;
	bCollsionNotValid: BOOL := FALSE;
	fDistance: LREAL;
	fVelocity: LREAL;
	fAcceleration: LREAL;
	fDeceleration: LREAL;
	fJerk: LREAL;
	fGap: LREAL;
	eBufferMode: E_MCBufferMode := E_MCBufferMode.ABORTING;
END_VAR
VAR_OUTPUT
	bDone: BOOL;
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
	bActive := FALSE;
	IF NOT stAxis.stAxisStatus.bEnabled OR stAxis.stAxisStatus.bError OR stAxis.stAxisStatus.bStopping THEN
		_nFailId := GVL_Motion.cErrNotReady;
		A_Fail();
	ELSE
		_stData.eType := E_McCmdType.MCMD_POSITION;
		_stData.bRelative := TRUE;
		_stData.bModulo := FALSE;
		_stData.nDirection := 0;
		_stData.nTargetRoad := 0;
		_stData.fTargetPos := 0;
		_stData.fDistance := fDistance;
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
			stAxis.stPLCTONC.eCommand := E_Command.COMMAND_ADDITIVE;
		ELSE
			_nFailId := _fbCh.nErrorId;
			A_Fail();
		END_IF
	END_IF
END_IF
IF _nState = 1 THEN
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
