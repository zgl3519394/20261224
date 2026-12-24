// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FC_BrakeVel
// === DECLARATION ===
// 离散精确制动曲线：返回下一周期允许的最大速度 u，使得
//   下一周期位移 u*dt 加上此后每周期减 fDec*dt 直到停止的总位移 <= fDist
// 与插补积分方式 s(k+1) = s(k) + v(k+1)*dt 严格一致，可零误差落点、无爬行、无超调
FUNCTION FC_BrakeVel : LREAL
VAR_INPUT
	fDist: LREAL;
	fDec: LREAL;
	fDt: LREAL;
END_VAR
VAR
	_fDelta: LREAL;
	_fM: LREAL;
	_fU: LREAL;
END_VAR

// === IMPLEMENTATION ===
IF fDist <= 0 OR fDec <= 0 OR fDt <= 0 THEN
	FC_BrakeVel := 0;
	RETURN;
END_IF
_fDelta := fDist / (fDec * fDt * fDt);
_fM := FC_FloorL((SQRT(1.0 + 8.0 * _fDelta) - 1.0) * 0.5);
// 浮点修正：保证 m(m+1)/2 <= delta < (m+1)(m+2)/2
IF (_fM + 1.0) * (_fM + 2.0) * 0.5 <= _fDelta THEN
	_fM := _fM + 1.0;
ELSIF _fM * (_fM + 1.0) * 0.5 > _fDelta AND _fM > 0 THEN
	_fM := _fM - 1.0;
END_IF
_fU := _fM * 0.5 + _fDelta / (_fM + 1.0);
FC_BrakeVel := _fU * fDec * fDt;
