// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/FTS_MCStop
// === DECLARATION ===
// V2 Stop：接口与 FTS_MCStop 相同。执行期间 bStopping=TRUE，其他 V2 指令被拒绝；
// 停止完成且 bExecute 变低后释放 bStopping
FUNCTION_BLOCK FTS_MCStop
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
	stAxis.stAxisStatus.bStopping := FALSE;
	_nState := 0;
END_IF
_fbTrig(CLK := bExecute);
IF _fbTrig.Q THEN
	bDone := FALSE;
	bError := FALSE;
	nErrorID := 0;
	bCommandAborted := FALSE;
	IF NOT stAxis.stAxisStatus.bEnabled THEN
		_nFailId := GVL_Motion.cErrNotReady;
		A_Fail();
	ELSE
		_stData.eType := E_McCmdType.MCMD_STOP;
		_stData.fDec := ABS(fDeceleration);
		_stData.fJerk := ABS(fJerk);
		_stData.stLink.bActive := FALSE;
		IF _fbCh.M_Issue(stAxis := stAxis, stData := _stData) THEN
			bBusy := TRUE;
			_nState := 1;
			stAxis.stAxisStatus.bStopping := TRUE;
			stAxis.stPLCTONC.eCommand := E_Command.COMMAND_STOP;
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
		// 去使能或轴错误
		bCommandAborted := TRUE;
		bBusy := FALSE;
		_nState := 2;
	ELSIF _fbCh.bError THEN
		_nFailId := _fbCh.nErrorId;
		A_Fail();
	END_IF
END_IF
