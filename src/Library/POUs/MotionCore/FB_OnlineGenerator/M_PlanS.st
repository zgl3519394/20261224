// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_OnlineGenerator/M_PlanS
// === DECLARATION ===
// 在线 7 段 S 型一周期（仅定位指令，_fJerk > 0）：
//  在 [-J, +J] 中取使"下一周期速度 + 加加速度受限停止距离"不越过目标和屏障、且不超过最大速度的最大加加速度；
//  接近目标速度已很小时进入落地阶段；目标或屏障突然变近而不可行时：
//  目标限制 -> 以 -J 增大减速度但不高于 T 型制动曲线，且不高于到屏障的制动曲线；屏障限制 -> 本周期按 T 型（含急停倍率），且不再加速
// 调用前 _fU、_nSig、_fDecUse、_fDB 已就绪；返回新的速度绝对值，并更新 _fA
METHOD PRIVATE M_PlanS : LREAL
VAR
	fSg: LREAL;
	fJ: LREAL;
	fU: LREAL;
	fAl: LREAL;
	fDtg: LREAL;
	fD: LREAL;
	fA1: LREAL;
	fU1: LREAL;
	bOkV: BOOL;
	bOkD: BOOL;
	bBest: BOOL;
	bPlusJ: BOOL;
	fBA: LREAL;
	fBU: LREAL;
	fLo: LREAL;
	fHi: LREAL;
	fMid: LREAL;
	fDl: LREAL;
	fUn: LREAL;
	fUt: LREAL;
	k: INT;
END_VAR
VAR CONSTANT
	cTiny: LREAL := 1.0E-9;
END_VAR
// === IMPLEMENTATION ===

fSg := INT_TO_LREAL(_nSig);
fJ := _fJerk;
fU := _fU;
fAl := fSg * _fA;
IF fU <= cTiny THEN
	fU := 0;
	fAl := MAX(fAl, 0.0);
END_IF
fDtg := fSg * (_fTargetS - _fS);
fD := MIN(fDtg, _fDB);

// 落地：目标限制、正在减速、速度已在几个周期的加加速度增量以内，且再加一步 +J 已不可行
// 换向过零时速度也很小，但目标还很远：不算落地；目标越过、屏障挡在目标之前时退出落地，恢复屏障检查
IF fDtg <= 0 OR fDtg > _fDB OR fDtg > 20.0 * fJ * _dt * _dt * _dt THEN
	_bLand := FALSE;
ELSIF NOT _bLand AND fAl <= 0 AND fU <= 3.0 * fJ * _dt * _dt THEN
	IF fDtg <= FC_StopDistS(fVel := fU, fAcc := fAl, fDec := _fDecUse, fJerk := fJ) + 3.0 * fU * _dt THEN
		_bLand := TRUE;
	ELSE
		fA1 := LIMIT(-_fDecUse, fAl + fJ * _dt, _fAcc);
		fU1 := LIMIT(0.0, fU + fA1 * _dt, _fVmax);
		_bLand := NOT (fU1 > cTiny AND fU1 * _dt + FC_StopDistS(fVel := fU1, fAcc := fA1, fDec := _fDecUse, fJerk := fJ) <= fD);
	END_IF
END_IF
IF _bLand THEN
	fDl := MAX(-fAl, fJ * _dt);
	fUn := MIN(MIN(FC_BrakeVel(fDist := fDtg, fDec := fDl, fDt := _dt), fU + fJ * _dt * _dt), _fVmax);
	_fA := fSg * (fUn - fU) / _dt;
	M_PlanS := fUn;
	RETURN;
END_IF

// 先试 +J；不行再试 -J；-J 可行时二分求最大可行加加速度（可行性对 j 单调）
bBest := FALSE;
bPlusJ := FALSE;
M_TrialS(fJerkTry := fJ, fU := fU, fAl := fAl, fDist := fD, fA1 => fA1, fU1 => fU1, bOkV => bOkV, bOkD => bOkD);
IF bOkV AND bOkD AND NOT (fU <= 0 AND fA1 <= cTiny) THEN
	bBest := TRUE;
	bPlusJ := TRUE;
	fBA := fA1;
	fBU := fU1;
ELSE
	M_TrialS(fJerkTry := -fJ, fU := fU, fAl := fAl, fDist := fD, fA1 => fA1, fU1 => fU1, bOkV => bOkV, bOkD => bOkD);
	IF bOkD AND NOT (fU <= 0 AND fA1 <= cTiny) THEN
		IF NOT bOkV THEN
			// 超过最大速度（指令降速）：以 -J 回落
			bBest := TRUE;
			fBA := fA1;
			fBU := fU1;
		ELSE
			fLo := -fJ;
			fHi := fJ;
			FOR k := 1 TO 8 DO   // 二分次数
				fMid := 0.5 * (fLo + fHi);
				M_TrialS(fJerkTry := fMid, fU := fU, fAl := fAl, fDist := fD, fA1 => fA1, fU1 => fU1, bOkV => bOkV, bOkD => bOkD);
				IF bOkV AND bOkD THEN
					fLo := fMid;
				ELSE
					fHi := fMid;
				END_IF
			END_FOR
			M_TrialS(fJerkTry := fLo, fU := fU, fAl := fAl, fDist := fD, fA1 => fA1, fU1 => fU1, bOkV => bOkV, bOkD => bOkD);
			IF NOT (fU <= 0 AND fA1 <= cTiny) THEN
				bBest := TRUE;
				fBA := fA1;
				fBU := fU1;
			END_IF
		END_IF
	END_IF
END_IF

IF NOT bBest THEN
	IF fDtg <= _fDB THEN
		// 目标突然变近（改目标）：以 -J 增大减速度，但不高于到目标的 T 型制动曲线
		fDl := MAX(-fAl, fJ * _dt);
		fUn := MIN(MIN(FC_BrakeVel(fDist := fDtg, fDec := fDl, fDt := _dt), fU + MAX(fAl, 0.0) * _dt + fJ * _dt * _dt), _fVmax);
		fUt := MAX(fU - _fDecUse * _dt, FC_BrakeVel(fDist := fDtg, fDec := _fDecUse, fDt := _dt));
		fUn := MAX(fUn, MIN(fU + MAX(fAl - fJ * _dt, -_fDecUse) * _dt, fUt));
		// 速度上限突然变小：以 -J 过渡到新上限，不在一个周期内跳变；仍不高于到目标的 T 型制动曲线，否则会冲过目标
		fUn := MAX(MIN(fUn, _fVmax), MIN(fU + MAX(fAl - fJ * _dt, -_fDecUse) * _dt, fUt));
		// 目标在屏障之内时仍要检查屏障：不高于到屏障的制动曲线，减速度最多到急停倍率
		_fUB := FC_BrakeVel(fDist := _fDB, fDec := _fDecUse, fDt := _dt);
		IF _fUB < fUn THEN
			fUn := MAX(_fUB, fU - _fDecUse * _fDecEmgRatio * _dt);
		END_IF
		fUn := MAX(fUn, 0.0);
	ELSE
		// 屏障突变（前车急停/实际位置偏离）或贴近屏障时略不可行：本周期按 T 型（允许急停倍率），
		// 但加速度不高于以 -J 回落的值，避免 T 型逻辑在这里重新加速
		fUn := M_PlanT();
		fUn := MAX(MIN(fUn, fU + MAX(fAl - fJ * _dt, -_fDecUse) * _dt), 0.0);
	END_IF
	// 即使加速度立刻归零，S 型也停不到屏障之前：不再按 -J 慢慢退掉正加速度（新指令的 J 较小时会追上前车），本周期直接归零
	IF fAl > 0 AND FC_StopDistS(fVel := fU, fAcc := 0.0, fDec := _fDecUse, fJerk := fJ) > _fDB THEN
		fUn := MIN(fUn, fU);
	END_IF
	_bLimited := _bLimited OR (_fDB < fDtg);
	_fA := fSg * (fUn - fU) / _dt;
	M_PlanS := fUn;
	RETURN;
END_IF
_bLimited := (_fDB < fDtg) AND NOT bPlusJ;
_fA := fSg * fBA;
M_PlanS := fBU;

