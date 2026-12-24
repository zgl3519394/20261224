// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FC_StopDist
// === DECLARATION ===
// 与 FC_BrakeVel 一致的离散停止距离：从速度 fVel 开始，下一周期起每周期减 fDec*dt
FUNCTION FC_StopDist : LREAL
VAR_INPUT
	fVel: LREAL;
	fDec: LREAL;
	fDt: LREAL;
END_VAR
VAR
	_fU: LREAL;
	_fM: LREAL;
END_VAR

// === IMPLEMENTATION ===
IF fVel <= 0 OR fDec <= 0 OR fDt <= 0 THEN
	FC_StopDist := 0;
	RETURN;
END_IF
_fU := fVel / (fDec * fDt);
_fM := FC_FloorL(_fU);
FC_StopDist := fDec * fDt * fDt * ((_fM + 1.0) * (_fU - _fM * 0.5) - _fU);
