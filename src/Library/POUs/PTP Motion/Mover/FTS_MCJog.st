// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Mover/FTS_MCJog
// === DECLARATION ===
// V2 点动：接口与 FTS_MCJog 相同。按下 -> 速度指令；松开 -> 按 fDeceleration 停止
FUNCTION_BLOCK FTS_MCJog
VAR_IN_OUT
	stAxis: ST_Axis;
END_VAR
VAR_INPUT
	bJogForward: BOOL;
	bJogBackward: BOOL;
	bCollsionNotValid: BOOL := FALSE;
	fVelocity: LREAL;
	fAcceleration: LREAL;
	fDeceleration: LREAL;
	fJerk: LREAL;
	fGap: LREAL;
END_VAR
VAR_OUTPUT
	bDone: BOOL;
	bBusy: BOOL;
	bCommandAborted: BOOL;
	bError: BOOL;
	nErrorID: UDINT;
END_VAR
VAR
	_fbTrigF: R_TRIG;
	_fbTrigB: R_TRIG;
	_fbCh: FB_McCmdHandle;
	_stData: ST_McCmdData;
	/// 0 空闲 1 点动中 2 停止中 3 结束
	_nState: INT;
	_nFailId: UDINT;
	_bJog: BOOL;
END_VAR

// === IMPLEMENTATION ===
_bJog := bJogForward XOR bJogBackward;
IF _nState = 3 AND NOT bJogForward AND NOT bJogBackward THEN
	bDone := FALSE;
	bError := FALSE;
	nErrorID := 0;
	bCommandAborted := FALSE;
	_nState := 0;
END_IF
_fbTrigF(CLK := bJogForward AND NOT bJogBackward);
_fbTrigB(CLK := bJogBackward AND NOT bJogForward);
IF (_fbTrigF.Q OR _fbTrigB.Q) AND (_nState = 0 OR _nState = 2 OR _nState = 3) THEN
	bDone := FALSE;
	bError := FALSE;
	nErrorID := 0;
	bCommandAborted := FALSE;
	IF NOT stAxis.stAxisStatus.bEnabled OR stAxis.stAxisStatus.bError OR stAxis.stAxisStatus.bStopping THEN
		_nFailId := GVL_Motion.cErrNotReady;
		A_Fail();
	ELSE
		_stData.eType := E_McCmdType.MCMD_VELOCITY;
		_stData.bRelative := FALSE;
		_stData.bModulo := FALSE;
		IF _fbTrigB.Q THEN
			_stData.nDirection := -1;
			stAxis.stPLCTONC.eCommand := E_Command.COMMAND_JOGBACKWARD;
		ELSE
			_stData.nDirection := 1;
			stAxis.stPLCTONC.eCommand := E_Command.COMMAND_JOGFORWARD;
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
		ELSE
			_nFailId := _fbCh.nErrorId;
			A_Fail();
		END_IF
	END_IF
END_IF
IF _nState = 1 AND NOT _bJog THEN
	// 松开：减速停止
	_stData.eType := E_McCmdType.MCMD_HALT;
	_stData.fDec := ABS(fDeceleration);
	IF _fbCh.M_Issue(stAxis := stAxis, stData := _stData) THEN
		_nState := 2;
	ELSE
		_nFailId := _fbCh.nErrorId;
		A_Fail();
	END_IF
END_IF
IF _nState = 1 OR _nState = 2 THEN
	_fbCh.M_Update();
	IF _fbCh.bDone AND _nState = 2 THEN
		bDone := TRUE;
		bBusy := FALSE;
		_nState := 3;
		stAxis.stPLCTONC.eCommand := E_Command.COMMAND_IDLE;
	ELSIF _fbCh.bAborted THEN
		bCommandAborted := TRUE;
		bBusy := FALSE;
		_nState := 3;
	ELSIF _fbCh.bError THEN
		_nFailId := _fbCh.nErrorId;
		A_Fail();
	END_IF
END_IF
