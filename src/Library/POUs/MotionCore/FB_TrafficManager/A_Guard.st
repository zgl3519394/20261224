// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_TrafficManager/A_Guard
// === IMPLEMENTATION ===
// 输入 _i, _j, _fSig, _fSJ, _stNF；输出 _fG（邻居未来位置的保守界），_bFault
_refShJ REF= GVL_Motion.aExt[_j].stShared;
_bJV2 := _refShJ.bV2 AND _refShJ.bEnabled;
_bJLost := _aLost[_j];
_bJConf := _bJLost AND _aLostTime[_j] >= GVL_Motion.stParam.fLostGraceTime;
IF _fSig > 0 THEN
	_nSideIdx := 0;
ELSE
	_nSideIdx := 1;
END_IF
_kJ := FC_FrameFind(stFrame := _stNF, nRoadId := _aObsRoad[_j]);
_fSegJ := 1;
IF _kJ <> 0 AND NOT _stNF.bCyclic THEN
	_fSegJ := _stNF.aSeg[_kJ].fSign;
END_IF
_fVJact := _fSegJ * _aObsV[_j];
IF _bJV2 THEN
	_fDecJ := _refShJ.fDec;
ELSE
	_fDecJ := GVL_Motion.apAxis[_j]^.stAxisParam.stDynamicDefault.fDefaultDeceleration;
END_IF
IF _fDecJ <= 0 THEN
	_fDecJ := 5000000;
END_IF
_fDecI := _refSh.fDec;
IF _fDecI <= 0 THEN
	_fDecI := _fDecJ;
END_IF

// 规划状态（非 V2 动子：规划 = 实际）
_fSJraw := _fSJ;
_fVJraw := _fVJact;
_fAJraw := 0;
_fJerkJ := 0;
IF _bJV2 THEN
	_fJerkJ := _refShJ.fJerk;
	IF FC_RoadToS(stFrame := _stNF, nRoadId := _refShJ.nRawRoad, fPos := _refShJ.fRawPos, fRefS := _fSJ, fS => _fTmp) THEN
		_fSJraw := _fTmp;
		_k := FC_FrameFind(stFrame := _stNF, nRoadId := _refShJ.nRawRoad);
		IF _stNF.bCyclic OR _k = 0 THEN
			_fVJraw := _refShJ.fRawVel;
			_fAJraw := _refShJ.fRawAcc;
		ELSE
			_fVJraw := _stNF.aSeg[_k].fSign * _refShJ.fRawVel;
			_fAJraw := _stNF.aSeg[_k].fSign * _refShJ.fRawAcc;
		END_IF
	END_IF
END_IF

// 停止点（离散一致）：远离我时假设它至少以我的减速度制动
IF _fVJraw * _fSig > 0 THEN
	_fDP := MAX(_fDecJ, _fDecI);
ELSE
	_fDP := _fDecJ;
END_IF
IF _fJerkJ > 0 AND _refSh.fJerk > 0 THEN
	// 本动子和邻居都按 S 型规划：邻居停止距离含加加速度限制，计入它当前的减速度；
	// 正加速度不计（邻居随时可能被它前方的屏障限制而不再加速，计入会高估它的停止点）
	IF _fVJraw >= 0 THEN
		_fDirJ := 1;
	ELSE
		_fDirJ := -1;
	END_IF
	// 邻居实际减速度可能大于它的指令减速度（急停、屏障制动）：按较大者计算
	_fDP := MAX(_fDP, -(_fDirJ * _fAJraw));
	// 远离我的邻居加加速度比我小时，按它的值会高估它的停止点（我跟不上它后段的减速）：取两者较大
	IF _fVJraw * _fSig > 0 THEN
		_fJerkJ := MAX(_fJerkJ, _refSh.fJerk);
	END_IF
	_fSPlan := _fSJraw + _fDirJ * FC_StopDistS(fVel := ABS(_fVJraw), fAcc := MIN(_fDirJ * _fAJraw, 0.0), fDec := _fDP, fJerk := _fJerkJ);
ELSIF _fVJraw > 0 THEN
	_fSPlan := _fSJraw + FC_StopDist(fVel := _fVJraw, fDec := _fDP, fDt := _dt);
ELSE
	_fSPlan := _fSJraw - FC_StopDist(fVel := -_fVJraw, fDec := _fDP, fDt := _dt);
END_IF
// 实际停止点；反馈丢失的邻居按最后可信状态 + 急停减速度（远离我时它最早可能停在哪里）
IF _fVJact * _fSig > 0 THEN
	IF _bJLost THEN
		_fDA := MAX(_fDecJ * _fEmgRatio, _fDecI);
	ELSE
		_fDA := MAX(_fDecJ, _fDecI);
	END_IF
ELSE
	_fDA := _fDecJ;
END_IF
IF _fVJact > 0 THEN
	_fSAct := _fSJ + FC_StopDist(fVel := _fVJact, fDec := _fDA, fDt := _dt);
ELSE
	_fSAct := _fSJ - FC_StopDist(fVel := -_fVJact, fDec := _fDA, fDt := _dt);
END_IF

IF NOT _bJV2 THEN
	_fG := _fSAct;
	_bFault := _bJLost;
	RETURN;
END_IF

IF _bJLost THEN
	// 反馈丢失：宽限期内保持丢失前的故障权重（不释放），超时后完全以最后可信状态为准
	IF _bJConf THEN
		_fWf := 1.0;
	ELSE
		_fWf := _aW[_j, _nSideIdx];
	END_IF
	_aWNew[_j, _nSideIdx] := MAX(_aWNew[_j, _nSideIdx], _fWf);
ELSE
	// 残差：期望实际位置（fLagTime 之前的输出） - 观测实际位置；正值 = 比预期更靠近我
	_fSExp := _fSJ;
	_nIdx := (_refShJ.nHistIdx + GVL_Motion.cMaxLag - _nLag) MOD GVL_Motion.cMaxLag;
	IF FC_RoadToS(stFrame := _stNF, nRoadId := _refShJ.aHistRoad[_nIdx], fPos := _refShJ.aHistPos[_nIdx], fRefS := _fSJ, fS => _fTmp) THEN
		_fSExp := _fTmp;
	END_IF
	_fRes := _fSig * (_fSExp - _fSJ);
	_fTol := GVL_Motion.stParam.fResTol + ABS(_refShJ.fOutVel) * GVL_Motion.stParam.fResTolTime;
	_fW := LIMIT(0.0, (_fRes - _fTol) / MAX(GVL_Motion.stParam.fResTol, 1.0), 1.0);
	_aWNew[_j, _nSideIdx] := MAX(_aWNew[_j, _nSideIdx], _fW);
	_fWf := MAX(_fW, _aW[_j, _nSideIdx]);
END_IF
_bFault := _fWf > 0 OR _bJConf;
IF _fSig > 0 THEN
	_fG := _fSPlan - _fWf * MAX(0.0, _fSPlan - _fSAct);
ELSE
	_fG := _fSPlan + _fWf * MAX(0.0, _fSAct - _fSPlan);
END_IF

