// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_OnlineGenerator/M_Accept
// === DECLARATION ===
// 校验并接受新指令，返回错误码（0 = 接受）
METHOD M_Accept : UDINT
VAR_INPUT
	stC: ST_McCmdData;
END_VAR
VAR
	_fAccC: LREAL;
	_fDecC: LREAL;
	_fVelC: LREAL;
	_fJerkC: LREAL;
	_stReq: ST_McFrame;
	_nCurRoad: UINT;
	_fCurPos: LREAL;
	_fSign: LREAL;
	_fL1: LREAL;
	_fL2: LREAL;
	_fSNew: LREAL;
	_bStill: BOOL;
	_fCur: LREAL;
	_fTgt: LREAL;
	_fD: LREAL;
	_fP: LREAL;
	_nTgt: UINT;
	_bPrevPos: BOOL;
	_nE: UDINT;
END_VAR

// === IMPLEMENTATION ===
M_Accept := 0;
_fAccC := ABS(stC.fAcc);
IF _fAccC = 0 THEN
	_fAccC := stAxis.stAxisParam.stDynamicDefault.fDefaultAccelaration;
END_IF
IF stAxis.stAxisParam.stDynamicDefault.fMaxAccelaration > 0 THEN
	_fAccC := MIN(_fAccC, stAxis.stAxisParam.stDynamicDefault.fMaxAccelaration);
END_IF
_fDecC := ABS(stC.fDec);
IF _fDecC = 0 THEN
	_fDecC := stAxis.stAxisParam.stDynamicDefault.fDefaultDeceleration;
END_IF
IF stAxis.stAxisParam.stDynamicDefault.fMaxDeceleration > 0 THEN
	_fDecC := MIN(_fDecC, stAxis.stAxisParam.stDynamicDefault.fMaxDeceleration);
END_IF
_fVelC := ABS(stC.fVelocity);
IF stAxis.stAxisParam.stDynamicDefault.fMaxVelocity > 0 THEN
	_fVelC := MIN(_fVelC, stAxis.stAxisParam.stDynamicDefault.fMaxVelocity);
END_IF
// 加加速度：只对定位指令生效，0 = T 型
_fJerkC := 0;
IF stC.eType = E_McCmdType.MCMD_POSITION THEN
	_fJerkC := ABS(stC.fJerk);
	IF _fJerkC > 0 AND stAxis.stAxisParam.stDynamicDefault.fMaxJerk > 0 THEN
		_fJerkC := MIN(_fJerkC, stAxis.stAxisParam.stDynamicDefault.fMaxJerk);
	END_IF
END_IF
IF _fAccC <= 0 OR _fDecC <= 0 THEN
	M_Accept := GVL_Motion.cErrParam;
	RETURN;
END_IF
// Stop 执行期间只接受 Stop（PLCopen：Stopping 状态不可被打断）
IF stAxis.stAxisStatus.bStopping AND stC.eType <> E_McCmdType.MCMD_STOP THEN
	M_Accept := GVL_Motion.cErrNotReady;
	RETURN;
END_IF
_bStill := (_fV = 0) AND (_nSettle >= _nWin);
_bPrevPos := _bCmdActive AND _stCmd.eType = E_McCmdType.MCMD_POSITION;
FC_SToRoad(stFrame := _stFrame, fS := _fS, nDirHint := 0, nRoadId => _nCurRoad, fPos => _fCurPos, fSegSign => _fSign);
IF NOT _bStill AND _nRawRoad <> 0 THEN
	// 运动中恰好在两段交界处时，以上周期输出时按运动方向选定的 road 为准（与 M_SwitchFrame 的换算一致）
	_nCurRoad := _nRawRoad;
	_fCurPos := _fRawPos;
	_fSign := _fRawSign;
END_IF

CASE stC.eType OF
	E_McCmdType.MCMD_POSITION:
		IF _fVelC <= 0 THEN
			M_Accept := GVL_Motion.cErrVelocityZero;
			RETURN;
		END_IF
		IF stC.stLink.bActive THEN
			// 接驳/摆渡：road1 + road2
			_fL1 := FC_RoadLength(stAxis := stAxis, nRoadId := stC.stLink.nRoad1);
			_fL2 := FC_RoadLength(stAxis := stAxis, nRoadId := stC.stLink.nRoad2);
			IF _fL1 <= 0 OR _fL2 <= 0 THEN
				M_Accept := GVL_Motion.cErrRoad;
				RETURN;
			END_IF
			_stReq := FC_FrameInit(nRoadId := stC.stLink.nRoad1, fLength := _fL1, bCyclic := FALSE);
			IF NOT FC_FrameAttach(stFrame := _stReq, nAtRoad := stC.stLink.nRoad1, bAtRoadEnd := stC.stLink.bRoad1End,
			                         nNewRoad := stC.stLink.nRoad2, fNewLength := _fL2, bNewRoadEnd := stC.stLink.bRoad2End) THEN
				M_Accept := GVL_Motion.cErrFrame;
				RETURN;
			END_IF
			IF FC_FrameFind(stFrame := _stReq, nRoadId := _nCurRoad) = 0 THEN
				M_Accept := GVL_Motion.cErrRoad;     // 当前不在 road1/road2 上
				RETURN;
			END_IF
			_nTgt := stC.nTargetRoad;
			IF _nTgt = 0 THEN
				_nTgt := stC.stLink.nRoad2;
			END_IF
		ELSE
			_nTgt := stC.nTargetRoad;
			IF _nTgt = 0 THEN
				_nTgt := _nCurRoad;
			END_IF
			IF FC_FrameFind(stFrame := _stFrame, nRoadId := _nTgt) <> 0 THEN
				_stReq := _stFrame;
			ELSIF _nTgt <> _nCurRoad THEN
				// 跨路段：在全局拓扑表上寻路，以当前 road 为第一段建立本条指令的运动坐标系
				IF _stFrame.bCyclic THEN
					M_Accept := GVL_Motion.cErrRoad;  // 环形 road 自成一体，不与其它 road 拼接
					RETURN;
				END_IF
				_nE := FC_TopoBuildFrame(stAxis := stAxis, stFrame := _stReq, nFrom := _nCurRoad, nTo := _nTgt);
				IF _nE <> 0 THEN
					M_Accept := _nE;
					RETURN;
				END_IF
			ELSE
				_fL1 := FC_RoadLength(stAxis := stAxis, nRoadId := _nTgt);
				IF _fL1 <= 0 THEN
					M_Accept := GVL_Motion.cErrRoad;
					RETURN;
				END_IF
				_stReq := FC_FrameInit(nRoadId := _nTgt, fLength := _fL1, bCyclic := (stAxis.stAxisParam.stRoadParam.nSysType = 3));
			END_IF
		END_IF
		IF NOT M_SwitchFrame(stReq := _stReq, bStill := _bStill) THEN
			M_Accept := GVL_Motion.cErrFrame;
			RETURN;
		END_IF
		FC_SToRoad(stFrame := _stFrame, fS := _fS, nDirHint := 0, nRoadId => _nCurRoad, fPos => _fCurPos, fSegSign => _fSign);

		IF stC.bRelative THEN
			// Additive：叠加在上一条位置指令的目标上；否则相对当前位置
			IF _bPrevPos THEN
				_fTargetS := _fTargetS + stC.fDistance * _fSign;
			ELSE
				_fTargetS := _fS + stC.fDistance * _fSign;
			END_IF
		ELSIF _stFrame.bCyclic AND stC.bModulo THEN
			_fP := _stFrame.fPeriod;
			_fCur := FTS_ModAbs(_fS, _fP);
			_fTgt := FTS_ModAbs(stC.fTargetPos, _fP);
			IF stC.nDirection >= 0 THEN
				_fD := FTS_ModAbs(_fTgt - _fCur, _fP);
			ELSE
				_fD := -FTS_ModAbs(_fCur - _fTgt, _fP);
			END_IF
			IF ABS(_fD) <= 1.0 THEN
				_fD := 0;
			END_IF
			// 已在要求的方向上运动且停不到目标之前：多走一圈（PLCopen MC_MoveModulo 语义），不反向倒回
			IF stC.nDirection >= 0 AND _fV > 0 THEN
				IF _fD < FC_StopDist(fVel := _fV, fDec := _fDecC, fDt := _dt) THEN
					_fD := _fD + _fP;
				END_IF
			ELSIF stC.nDirection < 0 AND _fV < 0 THEN
				IF -_fD < FC_StopDist(fVel := -_fV, fDec := _fDecC, fDt := _dt) THEN
					_fD := _fD - _fP;
				END_IF
			END_IF
			_fTargetS := _fS + _fD;
		ELSIF _stFrame.bCyclic THEN
			_fTargetS := stC.fTargetPos;    // 环形绝对位置：展开坐标（与 V1 一致）
		ELSE
			IF NOT FC_RoadToS(stFrame := _stFrame, nRoadId := _nTgt, fPos := stC.fTargetPos, fRefS := _fS, fS => _fSNew) THEN
				M_Accept := GVL_Motion.cErrTarget;
				RETURN;
			END_IF
			_fTargetS := _fSNew;
		END_IF
		IF NOT _stFrame.bCyclic AND GVL_Motion.stParam.bLimitRoadEnds THEN
			IF _fTargetS < _stFrame.fSMin + GVL_Motion.stParam.fRoadEndMargin - 1.0
			   OR _fTargetS > _stFrame.fSMax - GVL_Motion.stParam.fRoadEndMargin + 1.0 THEN
				M_Accept := GVL_Motion.cErrTarget;
				RETURN;
			END_IF
		END_IF
		_fVmax := _fVelC;

	E_McCmdType.MCMD_VELOCITY:
		IF _fVelC <= 0 THEN
			M_Accept := GVL_Motion.cErrVelocityZero;
			RETURN;
		END_IF
		// road 本地方向 -> 路径方向
		IF stC.nDirection >= 0 THEN
			_nVelDirS := 1;
		ELSE
			_nVelDirS := -1;
		END_IF
		IF _fSign < 0 THEN
			_nVelDirS := -_nVelDirS;
		END_IF
		_fVmax := _fVelC;

	E_McCmdType.MCMD_HALT, E_McCmdType.MCMD_STOP:
		_fVmax := 0;
ELSE
	M_Accept := GVL_Motion.cErrParam;
	RETURN;
END_CASE

_fAcc := _fAccC;
_fDec := _fDecC;
_fJerk := _fJerkC;
_bLand := FALSE;
_fGap := ABS(stC.fGap);
IF _fGap = 0 THEN
	_fGap := ABS(stAxis.stAxisParam.fGap);
END_IF
_stCmd := stC;
_bCmdActive := TRUE;
stExt.stStatus.eActiveType := stC.eType;
stExt.stStatus.fTargetS := _fTargetS;
