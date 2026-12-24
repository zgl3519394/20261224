// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_OnlineGenerator/A_Plan
// === IMPLEMENTATION ===
_bEmg := FALSE;
_bLimited := FALSE;
IF _bHoldOneCycle THEN
	// 框架刚切换：本周期屏障仍是旧框架数据，保持静止一个周期
	_bHoldOneCycle := FALSE;
	_fV := 0;
	_fA := 0;
	RETURN;
END_IF

_fDecUse := _fDec;
IF _fDecUse <= 0 THEN
	_fDecUse := stAxis.stAxisParam.stDynamicDefault.fDefaultDeceleration;
END_IF
IF _fDecUse <= 0 THEN
	_fDecUse := 5000000;
END_IF
IF stAxis.stAxisStatus.bError OR stExt.stStatus.bTrackFault THEN
	// 轴错误 / 跟随误差超限（交通管理器本周期给出）：以急停减速度停下，当前指令中止
	IF _bCmdActive THEN
		stExt.stStatus.nAbortSeq := _nLatchedSeq;
	END_IF
	_bCmdActive := FALSE;
	_fDecUse := _fDecUse * _fDecEmgRatio;
END_IF

// 运动方向
IF _fV > 0 THEN
	_nSig := 1;
ELSIF _fV < 0 THEN
	_nSig := -1;
ELSIF _bCmdActive AND _stCmd.eType = E_McCmdType.MCMD_POSITION THEN
	IF _fTargetS - _fS > cEps THEN
		_nSig := 1;
	ELSIF _fTargetS - _fS < -cEps THEN
		_nSig := -1;
	ELSE
		_nSig := 0;
	END_IF
ELSIF _bCmdActive AND _stCmd.eType = E_McCmdType.MCMD_VELOCITY THEN
	_nSig := _nVelDirS;
ELSE
	_nSig := 0;
END_IF

_bSAct := _fJerk > 0 AND _bCmdActive AND _stCmd.eType = E_McCmdType.MCMD_POSITION;
_fU := ABS(_fV);
_fUn := 0;
IF _nSig <> 0 THEN
	// 屏障：停止点不得越过。自身前沿取原始规划位置；实际位置超前规划超过残差容差时才改用实际位置。
	// 容差内的超前（停车时的伺服过冲、反馈噪声）已由 fMargin 覆盖；不留容差时，低速贴近屏障会因几微米的超前
	// 被判成需要急减速（仿真：窗口 0/1 时排队每次都触发，单周期约 9 m/s2）
	_fFront := _fS;
	_fTolSelf := GVL_Motion.stParam.fResTol + ABS(_fOutV) * GVL_Motion.stParam.fResTolTime;
	IF _nSig > 0 THEN
		IF stExt.stStatus.bActValid THEN
			_fFront := MAX(_fS, stExt.stStatus.fActS - _fTolSelf);
		END_IF
		_fDB := stExt.stStatus.fBarrierPos - _fFront;
	ELSE
		IF stExt.stStatus.bActValid THEN
			_fFront := MIN(_fS, stExt.stStatus.fActS + _fTolSelf);
		END_IF
		_fDB := _fFront - stExt.stStatus.fBarrierNeg;
	END_IF
	IF _bSAct THEN
		_fUn := M_PlanS();
	ELSE
		_fUn := M_PlanT();
	END_IF
	_fUn := MAX(_fUn, 0);
END_IF

_fVLast := _fV;
_fV := INT_TO_LREAL(_nSig) * _fUn;
_fS := _fS + _fV * _dt;
IF _nSig = 0 THEN
	_fA := 0;
ELSIF NOT _bSAct THEN
	_fA := (_fV - _fVLast) / _dt;
END_IF
IF _bCmdActive AND _stCmd.eType = E_McCmdType.MCMD_POSITION THEN
	IF ABS(_fTargetS - _fS) < cEps AND _fUn <= _fDecUse * _dt THEN
		_fS := _fTargetS;
	END_IF
END_IF
IF _bSAct AND ABS(_fTargetS - _fS) <= cEps AND ABS(_fV) <= _fJerk * _dt * _dt THEN
	// S 型落地：剩余速度已小于一个周期的加加速度增量
	_fS := _fTargetS;
	_fV := 0;
	_fA := 0;
END_IF
IF _fV = _fVLast THEN
	IF _nConstVel < 16#FFFFFFF THEN
		_nConstVel := _nConstVel + 1;
	END_IF
ELSE
	_nConstVel := 0;
END_IF
IF _bEmg THEN
	stExt.stStatus.nEmgCount := stExt.stStatus.nEmgCount + 1;
END_IF
