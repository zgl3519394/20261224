// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Mover/FTS_MCMoveAbsoluteForkCA
// === DECLARATION ===
// V2 接驳/摆渡定位：接口与 FTS_MCMoveAbsoluteForkCA 相同
//   stRoad1_Param：当前 road，fStartPosition->fEndPosition 的方向决定从 road1 哪一端驶出
//   stRoad2_Param：目标 road，fStartPosition->fEndPosition 的方向决定从 road2 哪一端驶入，目标 = fEndPosition
FUNCTION_BLOCK FTS_MCMoveAbsoluteForkCA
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
	stRoad1_Param: ST_ForKRoadParam;
	stRoad2_Param: ST_ForKRoadParam;
	fGap: LREAL;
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
	ELSIF stRoad1_Param.nRoadID = 0 OR stRoad2_Param.nRoadID = 0 OR stRoad1_Param.nRoadID = stRoad2_Param.nRoadID THEN
		_nFailId := GVL_Motion.cErrRoad;
		A_Fail();
	ELSE
		_stData.eType := E_McCmdType.MCMD_POSITION;
		_stData.bRelative := FALSE;
		_stData.bModulo := FALSE;
		_stData.nDirection := 0;
		_stData.nTargetRoad := stRoad2_Param.nRoadID;
		_stData.fTargetPos := stRoad2_Param.fEndPosition;
		_stData.fVelocity := ABS(fVelocity);
		_stData.fAcc := ABS(fAcceleration);
		_stData.fDec := ABS(fDeceleration);
		_stData.fJerk := ABS(fJerk);
		_stData.fGap := ABS(fGap);
		_stData.bNoCollision := bCollsionNotValid;
		_stData.stLink.bActive := TRUE;
		_stData.stLink.nRoad1 := stRoad1_Param.nRoadID;
		_stData.stLink.bRoad1End := (stRoad1_Param.fEndPosition >= stRoad1_Param.fStartPosition);
		_stData.stLink.nRoad2 := stRoad2_Param.nRoadID;
		_stData.stLink.bRoad2End := (stRoad2_Param.fEndPosition < stRoad2_Param.fStartPosition);
		IF _fbCh.M_Issue(stAxis := stAxis, stData := _stData) THEN
			bBusy := TRUE;
			_nState := 1;
			// 仅供 HMI 显示，与 V1 字段含义一致
			stAxis.stPLCTONC.eCommand := E_Command.COMMAND_ABSOLUTEFORK;
			stAxis.stPLCTONC.nRoadID_1 := stRoad1_Param.nRoadID;
			stAxis.stPLCTONC.nRoadID_2 := stRoad2_Param.nRoadID;
			stAxis.stPLCTONC.bRoadDirection := _stData.stLink.bRoad2End;
			stAxis.stPLCTONC.fTargetPos := stRoad2_Param.fEndPosition;
			stAxis.stPLCTONC.fRoad1_Length := FC_RoadLength(stAxis := stAxis, nRoadId := stRoad1_Param.nRoadID);
			stAxis.stPLCTONC.fRoad2_Length := FC_RoadLength(stAxis := stAxis, nRoadId := stRoad2_Param.nRoadID);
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
		stAxis.stPLCTONC.nRoadID_1 := 0;
		stAxis.stPLCTONC.nRoadID_2 := 0;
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
