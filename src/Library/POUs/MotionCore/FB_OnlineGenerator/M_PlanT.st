// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_OnlineGenerator/M_PlanT
// === DECLARATION ===
// T 型（梯形）一周期：速度 = min(指令速度, 到目标的离散制动曲线, 到屏障的离散制动曲线)，受加/减速度限制。
// 调用前 _fU、_nSig、_fDecUse、_fDB 已就绪；返回新的速度绝对值，并给出 _bLimited/_bEmg
METHOD PRIVATE M_PlanT : LREAL

// === IMPLEMENTATION ===
IF _bCmdActive AND (_stCmd.eType = E_McCmdType.MCMD_POSITION OR _stCmd.eType = E_McCmdType.MCMD_VELOCITY) THEN
	_fUCmd := _fVmax;
ELSE
	_fUCmd := 0;
END_IF
IF _bCmdActive AND _stCmd.eType = E_McCmdType.MCMD_POSITION THEN
	_fUCmd := MIN(_fUCmd, FC_BrakeVel(fDist := INT_TO_LREAL(_nSig) * (_fTargetS - _fS), fDec := _fDecUse, fDt := _dt));
END_IF
_fUn := MAX(_fU - _fDecUse * _dt, MIN(_fUCmd, _fU + _fAcc * _dt));

_fUB := FC_BrakeVel(fDist := _fDB, fDec := _fDecUse, fDt := _dt);
IF _fUB < _fUn THEN
	_bLimited := TRUE;
	IF _fUB < _fU - _fDecUse * _dt * 1.001 THEN
		// 屏障突变（前车急停/实际位置偏离）：允许超出指令减速度，最大 _fDecEmgRatio 倍
		_bEmg := TRUE;
		_fUn := MAX(_fUB, _fU - _fDecUse * _fDecEmgRatio * _dt);
	ELSE
		_fUn := MAX(_fUB, _fU - _fDecUse * _dt);
	END_IF
END_IF
M_PlanT := _fUn;
