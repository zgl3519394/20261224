// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Mover/FTS_MCMoveAbsolute
// === DECLARATION ===
// V2 绝对定位：接口与 FTS_MCMoveAbsolute 相同。防碰撞由快任务 V2 运动核在线完成，
// 不再在此截断目标；fGap=0 时使用 stAxisParam.fGap（不会像 V1 那样关闭防碰撞）
FUNCTION_BLOCK FTS_MCMoveAbsolute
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
	eBufferMode: E_MCBufferMode := E_MCBufferMode.ABORTING;
	/// 目标 road（可选，不接或 0 = 当前 road，与原来行为相同）。不是当前 road 时按全局拓扑表自动寻路，
	/// fPosition 是目标 road 上的本地位置
	nRoadID: UINT := 0;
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
	/// 0 空闲 1 执行中 2 结束（输出保持到 bExecute 变低）
	_nState: INT;
	_nFailId: UDINT;
	_fLastPos: LREAL;
	_fLastVel: LREAL;
	_fLastAcc: LREAL;
	_fLastDec: LREAL;
	_fLastGap: LREAL;
	_nLastRoad: UINT;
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
			stAxis.stPLCTONC.eCommand := E_Command.COMMAND_ABSOLUTE;
			stAxis.stPLCTONC.fTargetPos := fPosition;
			stAxis.stPLCTONC.fTargetVelocity := ABS(fVelocity);
		ELSE
			_nFailId := _fbCh.nErrorId;
			A_Fail();
		END_IF
	END_IF
END_IF
IF _nState = 1 THEN
	IF bContinuousUpdate AND (fPosition <> _fLastPos OR fVelocity <> _fLastVel OR fAcceleration <> _fLastAcc
	                          OR fDeceleration <> _fLastDec OR fGap <> _fLastGap OR nRoadID <> _nLastRoad) THEN
		A_Compose();
		_fbCh.M_Issue(stAxis := stAxis, stData := _stData);
		stAxis.stPLCTONC.fTargetPos := fPosition;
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
