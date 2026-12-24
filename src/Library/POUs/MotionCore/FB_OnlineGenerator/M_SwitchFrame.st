// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_OnlineGenerator/M_SwitchFrame
// === DECLARATION ===
// 新指令需要的框架 stReq：
//  1) 当前框架已包含所需 road -> 沿用
//  2) stReq 是当前框架的一致扩展（摆渡起步）-> 直接切换，状态不变
//  3) 静止 -> 按 road 本地位置重建状态
//  4) 运动中 -> 当前所在 road 在新框架内时，全部规划状态做一次坐标换算（M_Rebase）
//  否则拒绝
METHOD M_SwitchFrame : BOOL
VAR_INPUT
	stReq: ST_McFrame;
	bStill: BOOL;
END_VAR
VAR
	_nR: UINT;
	_fP: LREAL;
	_fSg: LREAL;
	_fSNew: LREAL;
	_kNew: UINT;
	_fSigma: LREAL;
	_fC: LREAL;
END_VAR

// === IMPLEMENTATION ===
M_SwitchFrame := FALSE;
IF FC_FrameHasRoads(stFrame := _stFrame, stReq := stReq) THEN
	M_SwitchFrame := TRUE;
	RETURN;
END_IF
IF FC_FrameCovers(stBig := stReq, stSmall := _stFrame) THEN
	_stFrame := stReq;
	M_SwitchFrame := TRUE;
	RETURN;
END_IF
IF bStill THEN
	FC_SToRoad(stFrame := _stFrame, fS := _fS, nDirHint := 0, nRoadId => _nR, fPos => _fP, fSegSign => _fSg);
	IF FC_RoadToS(stFrame := stReq, nRoadId := _nR, fPos := _fP, fRefS := _fP, fS => _fSNew) THEN
		_stFrame := stReq;
		_fS := _fSNew;
		_fV := 0;
		_fA := 0;
		M_ResetFilter(fVal := _fS);
		_bHoldOneCycle := TRUE;
		M_SwitchFrame := TRUE;
	END_IF
	RETURN;
END_IF
// 4) 运动中换坐标系：新旧坐标系都是一维的，只差一个平移和方向，s' = _fC + _fSigma * s。
//    把全部规划状态换算一次，位置和速度保持连续，不需要停下
IF _stFrame.bCyclic OR stReq.bCyclic THEN
	RETURN;
END_IF
_kNew := FC_FrameFind(stFrame := stReq, nRoadId := _nRawRoad);
IF _kNew = 0 THEN
	RETURN;
END_IF
_fSigma := stReq.aSeg[_kNew].fSign * _fRawSign;
_fC := stReq.aSeg[_kNew].fOffset + stReq.aSeg[_kNew].fSign * _fRawPos - _fSigma * _fS;
IF _nOutRoad <> _nRawRoad THEN
	// 滤波后的输出还在上一段 road 上：新坐标系必须也包含那一段，且换算结果一致
	_kNew := FC_FrameFind(stFrame := stReq, nRoadId := _nOutRoad);
	IF _kNew = 0 THEN
		RETURN;
	END_IF
	IF ABS(stReq.aSeg[_kNew].fOffset + stReq.aSeg[_kNew].fSign * _fOutPos - (_fC + _fSigma * _fOutS)) > 1.0E-3 THEN
		RETURN;
	END_IF
END_IF
M_Rebase(fC := _fC, fSigma := _fSigma);
_stFrame := stReq;
M_SwitchFrame := TRUE;
