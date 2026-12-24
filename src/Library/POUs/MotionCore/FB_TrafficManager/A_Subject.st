// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_TrafficManager/A_Subject
// === IMPLEMENTATION ===
_refSh REF= GVL_Motion.aExt[_i].stShared;
_refSt REF= GVL_Motion.aExt[_i].stStatus;
IF NOT _refSh.bV2 OR NOT _refSh.bEnabled THEN
	_refSt.fBarrierPos := GVL_Motion.cBig;
	_refSt.fBarrierNeg := -GVL_Motion.cBig;
	_refSt.nAheadId := 0;
	_refSt.nBehindId := 0;
	_refSt.fGapAhead := GVL_Motion.cBig;
	_refSt.fGapBehind := GVL_Motion.cBig;
	_refSt.bFaultAhead := FALSE;
	_refSt.bFaultBehind := FALSE;
	_refSt.bActValid := FALSE;
	_refSt.fTrackErr := 0;
	_refSt.bTrackFault := FALSE;
	RETURN;
END_IF
IF NOT _aTracked[_i] THEN
	// 使能中但从未得到实际位置：保持上周期屏障，不放开
	_refSt.bActValid := FALSE;
	_refSt.fTrackErr := 0;
	_refSt.bTrackFault := FALSE;
	RETURN;
END_IF

// 邻居框架 = 运动框架 + 生效连接（只扩展，不改变已有映射）
_stNF := _refSh.stFrame;
FOR _nPass := 1 TO 2 DO
	FOR _k := 1 TO _nLinks DO
		IF FC_FrameFind(stFrame := _stNF, nRoadId := _aLink[_k].nRoad1) <> 0 THEN
			FC_FrameAttach(stFrame := _stNF, nAtRoad := _aLink[_k].nRoad1, bAtRoadEnd := _aLink[_k].bRoad1End,
			                  nNewRoad := _aLink[_k].nRoad2, fNewLength := FC_RoadLength(stAxis := GVL_Motion.apAxis[_i]^, nRoadId := _aLink[_k].nRoad2), bNewRoadEnd := _aLink[_k].bRoad2End);
		ELSIF FC_FrameFind(stFrame := _stNF, nRoadId := _aLink[_k].nRoad2) <> 0 THEN
			FC_FrameAttach(stFrame := _stNF, nAtRoad := _aLink[_k].nRoad2, bAtRoadEnd := _aLink[_k].bRoad2End,
			                  nNewRoad := _aLink[_k].nRoad1, fNewLength := FC_RoadLength(stAxis := GVL_Motion.apAxis[_i]^, nRoadId := _aLink[_k].nRoad1), bNewRoadEnd := _aLink[_k].bRoad1End);
		END_IF
	END_FOR
END_FOR

// 自身实际位置（路径坐标）。反馈丢失时是最后可信位置，只用于找邻居，不作为有效实际位置交给插补器
_refSt.bActValid := FC_RoadToS(stFrame := _stNF, nRoadId := _aObsRoad[_i], fPos := _aObsX[_i], fRefS := _refSt.fRawS, fS => _fActSi);
IF NOT _refSt.bActValid THEN
	_fActSi := _refSt.fRawS;
END_IF
// 实际位置所在的 road 不在运动坐标系及其相邻 road 内：动子实际走的不是规划的那条路
_bOff := NOT _refSt.bActValid AND NOT _aLost[_i];
IF _bOff AND _refSt.fRawV <> 0 THEN
	_aOffTime[_i] := _aOffTime[_i] + _dt;
ELSE
	_aOffTime[_i] := 0;
END_IF
_refSt.bOffPath := _bOff;
IF _aLost[_i] THEN
	_refSt.bActValid := FALSE;
END_IF
_refSt.fActS := _fActSi;
_fHalfI := 0.5 * ABS(GVL_Motion.apAxis[_i]^.stAxisParam.fClampLength);
_fVi := _refSt.fRawV;

FOR _nSide := 0 TO 1 DO
	IF _nSide = 0 THEN
		_fSig := 1;
	ELSE
		_fSig := -1;
	END_IF
	A_FindNeighbor();
	_fB := _fSig * GVL_Motion.cBig;
	_bFault := FALSE;
	_fPhysGap := GVL_Motion.cBig;
	IF _j <> 0 THEN
		_fHalfJ := 0.5 * ABS(GVL_Motion.apAxis[_j]^.stAxisParam.fClampLength);
		_fPhysGap := _fSig * (_fSJ - _fActSi) - _fHalfI - _fHalfJ;
		IF NOT _refSh.bNoCollision THEN
			A_Guard();
			_fDist := _fHalfI + _fHalfJ + _refSh.fGap + GVL_Motion.stParam.fMargin;
			IF _fSig * _fVi > 0 AND GVL_Motion.stParam.fReserveRatio > 0 THEN
				_fDist := _fDist + GVL_Motion.stParam.fReserveRatio
				          * (FC_StopDist(fVel := ABS(_fVi), fDec := _refSh.fDecEmg, fDt := _dt) + ABS(_fVi) * GVL_Motion.stParam.fReactTime);
			END_IF
			_fB := _fG - _fSig * _fDist;
		END_IF
	END_IF
	IF GVL_Motion.stParam.bLimitRoadEnds AND NOT _refSh.stFrame.bCyclic THEN
		IF _fSig > 0 THEN
			_fB := MIN(_fB, _refSh.stFrame.fSMax - GVL_Motion.stParam.fRoadEndMargin);
		ELSE
			_fB := MAX(_fB, _refSh.stFrame.fSMin + GVL_Motion.stParam.fRoadEndMargin);
		END_IF
	END_IF
	IF _nSide = 0 THEN
		_refSt.fBarrierPos := _fB;
		_refSt.nAheadId := _j;
		_refSt.fGapAhead := _fPhysGap;
		_refSt.bFaultAhead := _bFault;
	ELSE
		_refSt.fBarrierNeg := _fB;
		_refSt.nBehindId := _j;
		_refSt.fGapBehind := _fPhysGap;
		_refSt.bFaultBehind := _bFault;
	END_IF
END_FOR

// 运动坐标系内部的接缝：拓扑表里有这条连接但当前未接通（摆渡 road 已离开）时，动子本体不得越过接缝，
// 停在路段端点等待；重新接通后自动继续。拓扑表里没有登记的接缝（只由接驳指令给出）不受影响
IF NOT _refSh.stFrame.bCyclic AND _refSh.stFrame.nSegCount > 1 THEN
	FOR _k1 := 1 TO MIN(_refSh.stFrame.nSegCount, GVL_Motion.cMaxSeg) - 1 DO
		FOR _k2 := _k1 + 1 TO MIN(_refSh.stFrame.nSegCount, GVL_Motion.cMaxSeg) DO
			_bAdj := TRUE;
			IF ABS(_refSh.stFrame.aSeg[_k1].fSMax - _refSh.stFrame.aSeg[_k2].fSMin) < 1.0E-3 THEN
				_fJoint := _refSh.stFrame.aSeg[_k1].fSMax;
			ELSIF ABS(_refSh.stFrame.aSeg[_k1].fSMin - _refSh.stFrame.aSeg[_k2].fSMax) < 1.0E-3 THEN
				_fJoint := _refSh.stFrame.aSeg[_k1].fSMin;
			ELSE
				_bAdj := FALSE;
			END_IF
			IF _bAdj THEN
				_bKnown := FALSE;
				_bConn := FALSE;
				FOR _k := 1 TO MIN(GVL_Motion.nTopoCount, GVL_Motion.cMaxTopo) DO
					IF (GVL_Motion.aTopo[_k].nRoad1 = _refSh.stFrame.aSeg[_k1].nRoadId AND GVL_Motion.aTopo[_k].nRoad2 = _refSh.stFrame.aSeg[_k2].nRoadId)
					   OR (GVL_Motion.aTopo[_k].nRoad1 = _refSh.stFrame.aSeg[_k2].nRoadId AND GVL_Motion.aTopo[_k].nRoad2 = _refSh.stFrame.aSeg[_k1].nRoadId) THEN
						_bKnown := TRUE;
						IF GVL_Motion.aTopo[_k].bActive THEN
							_bConn := TRUE;
						END_IF
					END_IF
				END_FOR
				IF _bKnown AND NOT _bConn THEN
					IF _fJoint >= _refSt.fRawS THEN
						_refSt.fBarrierPos := MIN(_refSt.fBarrierPos, _fJoint - _fHalfI - GVL_Motion.stParam.fMargin);
					ELSE
						_refSt.fBarrierNeg := MAX(_refSt.fBarrierNeg, _fJoint + _fHalfI + GVL_Motion.stParam.fMargin);
					END_IF
				END_IF
			END_IF
		END_FOR
	END_FOR
END_IF

// 自身反馈丢失超过宽限时间：按指令减速度停下（屏障放在自身规划停止点），静止后不再起动
IF _aLost[_i] AND _aLostTime[_i] >= GVL_Motion.stParam.fLostGraceTime AND GVL_Motion.stParam.bStopLostMover THEN
	_fS0 := _refSt.fRawS;
	_fV0 := _refSt.fRawV;
	IF _fV0 > 0 THEN
		_fStop := _fS0 + FC_StopDist(fVel := _fV0, fDec := _refSh.fDec, fDt := _dt);
	ELSIF _fV0 < 0 THEN
		_fStop := _fS0 - FC_StopDist(fVel := -_fV0, fDec := _refSh.fDec, fDt := _dt);
	ELSE
		_fStop := _fS0;
	END_IF
	_refSt.fBarrierPos := MIN(_refSt.fBarrierPos, MAX(_fS0, _fStop));
	_refSt.fBarrierNeg := MAX(_refSt.fBarrierNeg, MIN(_fS0, _fStop));
END_IF

A_CompatPointers();

// 诊断：本动子跟随误差 |期望实际位置(输出延迟 fLagTime) - 观测实际位置|，用于整定 fMargin / fResTol
// 规划在运动（fRawV <> 0）时也计算：低速点动顶住障碍时输出速度低于 fLagEstMinVel，否则不会触发跟随误差停止
_refSt.fTrackErr := 0;
IF _refSt.bActValid AND (ABS(_refSt.fOutV) > GVL_Motion.stParam.fLagEstMinVel OR _refSt.fRawV <> 0) THEN
	_nIdx := (_refSh.nHistIdx + GVL_Motion.cMaxLag - _nLag) MOD GVL_Motion.cMaxLag;
	IF FC_RoadToS(stFrame := _stNF, nRoadId := _refSh.aHistRoad[_nIdx], fPos := _refSh.aHistPos[_nIdx], fRefS := _fActSi, fS => _fTmp) THEN
		_refSt.fTrackErr := ABS(_fTmp - _fActSi);
		_refSt.fTrackErrMax := MAX(_refSt.fTrackErrMax, _refSt.fTrackErr);
	END_IF
END_IF
// 跟随误差超限：插补器本周期急停并中止指令。被卡住/失控的动子规划不得继续前进——
// 环形上规划领先实际超过半圈后最近镜像会翻转，残差变号、故障权重释放，邻居会按错误位置推进（仿真 S5）
_bTF := (GVL_Motion.stParam.fTrackErrLimit > 0 AND _refSt.fTrackErr > GVL_Motion.stParam.fTrackErrLimit)
        OR (_aOffTime[_i] > GVL_Motion.stParam.fLostGraceTime);
IF _bTF AND NOT _refSt.bTrackFault THEN
	_refSt.nTrackFaults := _refSt.nTrackFaults + 1;
END_IF
_refSt.bTrackFault := _bTF;

// 诊断：匀速时 输出->实际 的滞后时间（用于整定 stParam.fLagTime）
IF ABS(_refSt.fOutV) > GVL_Motion.stParam.fLagEstMinVel AND _refSt.bActValid THEN
	_fLagNow := (_refSt.fOutS - _fActSi) / _refSt.fOutV;
	IF _fLagNow > -0.05 AND _fLagNow < 0.2 THEN
		_aLagF[_i] := _aLagF[_i] + 0.01 * (_fLagNow - _aLagF[_i]);
		_refSt.fLagEstimate := _aLagF[_i];
	END_IF
END_IF
