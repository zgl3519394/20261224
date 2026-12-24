// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_OnlineGenerator/M_TrialS
// === DECLARATION ===
// S 型试算一个加加速度：下一周期的加速度/速度，以及是否满足最大速度、停止距离约束
METHOD PRIVATE M_TrialS
VAR_INPUT
	fJerkTry: LREAL;
	fU: LREAL;
	fAl: LREAL;
	fDist: LREAL;
END_VAR
VAR_OUTPUT
	fA1: LREAL;
	fU1: LREAL;
	bOkV: BOOL;
	bOkD: BOOL;
END_VAR

// === IMPLEMENTATION ===
fA1 := LIMIT(-_fDecUse, fAl + fJerkTry * _dt, _fAcc);
fU1 := fU + fA1 * _dt;
IF fU1 < 0 THEN
	fU1 := 0;
	fA1 := -fU / _dt;
ELSIF fU1 > _fVmax AND fU <= _fVmax THEN
	fU1 := _fVmax;
	fA1 := (_fVmax - fU) / _dt;
END_IF
bOkV := fU1 + fA1 * ABS(fA1) / (2.0 * _fJerk) <= _fVmax + 1.0E-9;
bOkD := fU1 * _dt + FC_StopDistS(fVel := fU1, fAcc := fA1, fDec := _fDecUse, fJerk := _fJerk) <= fDist + 1.0E-9;
