// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FC_StopDistS
// === DECLARATION ===
// 加加速度受限的停止距离（连续时间，7 段 S 型的减速段）：
// 从速度 fVel（>= 0）、沿运动方向的加速度 fAcc（正 = 仍在加速）开始，
// 以 ±fJerk 改变加速度、减速度不超过 fDec，把速度和加速度同时降到 0 所走过的距离
// fJerk <= 0 时退化为 v^2/(2*fDec)
FUNCTION FC_StopDistS : LREAL
VAR_INPUT
	fVel: LREAL;
	fAcc: LREAL;
	fDec: LREAL;
	fJerk: LREAL;
END_VAR
VAR
	_fU: LREAL;
	_fA: LREAL;
	_fJ: LREAL;
	_fT: LREAL;
	_fR: LREAL;
	_fDp: LREAL;
	_fTh: LREAL;
	_fD: LREAL;
	_k: INT;
END_VAR
// === IMPLEMENTATION ===
FC_StopDistS := 0;
_fU := MAX(fVel, 0.0);
_fA := fAcc;
IF (_fU <= 0 AND _fA <= 0) OR fDec <= 0 THEN
	RETURN;
END_IF
IF fJerk <= 0 THEN
	FC_StopDistS := _fU * _fU / (2.0 * fDec);
	RETURN;
END_IF
IF _fA < 0 AND _fU <= _fA * _fA / (2.0 * fJerk) THEN
	// 只需把减速度以 +J 收回到 0 就能停下
	_fR := MAX(_fA * _fA - 2.0 * fJerk * _fU, 0.0);
	_fT := (-_fA - SQRT(_fR)) / fJerk;
	FC_StopDistS := _fU * _fT + _fA * _fT * _fT * 0.5 + fJerk * _fT * _fT * _fT / 6.0;
	RETURN;
END_IF
// -J 到减速度 _fDp，匀减速 _fTh，+J 回到 0；达不到 fDec 时取三角形峰值
_fDp := fDec;
_fTh := (_fU + _fA * _fA / (2.0 * fJerk) - _fDp * _fDp / fJerk) / _fDp;
IF _fTh < 0 THEN
	_fDp := SQRT(fJerk * _fU + _fA * _fA * 0.5);
	_fTh := 0;
END_IF
_fD := 0;
FOR _k := 1 TO 3 DO
	CASE _k OF
		1:
			_fT := (_fA + _fDp) / fJerk;
			_fJ := -fJerk;
		2:
			_fT := _fTh;
			_fJ := 0;
	ELSE
		_fT := _fDp / fJerk;
		_fJ := fJerk;
	END_CASE
	_fD := _fD + _fU * _fT + _fA * _fT * _fT * 0.5 + _fJ * _fT * _fT * _fT / 6.0;
	_fU := _fU + _fA * _fT + _fJ * _fT * _fT * 0.5;
	_fA := _fA + _fJ * _fT;
END_FOR
FC_StopDistS := MAX(_fD, 0.0);
