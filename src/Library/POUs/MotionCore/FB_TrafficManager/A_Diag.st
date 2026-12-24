// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_TrafficManager/A_Diag
// === IMPLEMENTATION ===
// 全局诊断：丢失数量、最大跟随误差、反馈间隔、所需最小 fMargin
// fMargin 必须覆盖：前车未被判为偏离前允许的残差（fResTol + v*fResTolTime）
//                 + 后车自身跟随误差 + 重复反馈桥接期间的预测误差（v*fFbStaleTime）
nLostCount := 0;
_fTrkMax := 0;
_fFbIntMax := 0;
IF _bDiagReset THEN
	_fVelMax := 0;
END_IF
FOR _q := 1 TO _n DO
	IF _aLost[_q] THEN
		nLostCount := nLostCount + 1;
	END_IF
	_fTrkMax := MAX(_fTrkMax, GVL_Motion.aExt[_q].stStatus.fTrackErrMax);
	_fFbIntMax := MAX(_fFbIntMax, GVL_Motion.aExt[_q].stStatus.fFbIntervalMax);
	IF GVL_Motion.aExt[_q].stShared.bV2 AND GVL_Motion.aExt[_q].stShared.bEnabled THEN
		_fVelMax := MAX(_fVelMax, ABS(GVL_Motion.aExt[_q].stShared.fOutVel));
	END_IF
END_FOR
GVL_Motion.nLostCount := nLostCount;
GVL_Motion.fTrackErrMaxAll := _fTrkMax;
GVL_Motion.fFbIntervalMaxAll := _fFbIntMax;
GVL_Motion.fVelMaxSeen := _fVelMax;
GVL_Motion.fMarginNeeded := GVL_Motion.stParam.fResTol + _fVelMax * GVL_Motion.stParam.fResTolTime
                           + _fTrkMax + _fVelMax * MAX(0.0, GVL_Motion.stParam.fFbStaleTime);
GVL_Motion.bMarginLow := GVL_Motion.stParam.fMargin < GVL_Motion.fMarginNeeded;

// 满环诊断：屏障用上一周期的前车数据，匀速跟车需要间距 D + v*dt。
// 环形 road 上若 环长 - Σ最小中心距 < 车数 * v * dt，所有动子都贴着屏障跑，扰动产生的走走停停波会一直绕环转（仿真 S3）。
// v_ff = (环长 - Σ最小中心距) / (车数 * dt) 是该环能匀速跑的最高速度；有动子规划速度超过它即置位（锁存到 bResetDiag）
// 注：未计入 fReserveRatio 的速度相关预留
IF _bDiagReset THEN
	_bRingPacked := FALSE;
END_IF
_fRingVff := GVL_Motion.cBig;
FOR _r := 1 TO GVL_MC.cRoadNum DO
	_nCnt := _aCount[_r];
	IF _nCnt >= 2 THEN
		_q := _aList[_r, 1];
		_fLen := FC_RoadLength(stAxis := GVL_Motion.apAxis[_q]^, nRoadId := _r);
		IF GVL_Motion.apAxis[_q]^.stAxisParam.stRoadParam.nSysType = 3 AND _fLen > 0 THEN
			_fSumD := 0;
			_fVRing := 0;
			FOR _k := 1 TO _nCnt DO
				_q := _aList[_r, _k];
				IF _k < _nCnt THEN
					_m := _aList[_r, _k + 1];
				ELSE
					_m := _aList[_r, 1];
				END_IF
				IF GVL_Motion.aExt[_q].stShared.bV2 THEN
					_fTmp := GVL_Motion.aExt[_q].stShared.fGap;
				ELSE
					_fTmp := ABS(GVL_Motion.apAxis[_q]^.stAxisParam.fGap);
				END_IF
				_fSumD := _fSumD + 0.5 * ABS(GVL_Motion.apAxis[_q]^.stAxisParam.fClampLength) + 0.5 * ABS(GVL_Motion.apAxis[_m]^.stAxisParam.fClampLength)
				          + _fTmp + GVL_Motion.stParam.fMargin;
				IF GVL_Motion.aExt[_q].stShared.bV2 AND GVL_Motion.aExt[_q].stShared.bEnabled THEN
					_fVRing := MAX(_fVRing, ABS(GVL_Motion.aExt[_q].stShared.fRawVel));
				END_IF
			END_FOR
			_fTmp := MAX(0.0, _fLen - _fSumD) / (UINT_TO_LREAL(_nCnt) * _dt);
			_fRingVff := MIN(_fRingVff, _fTmp);
			IF _fVRing > _fTmp + 1000.0 THEN
				_bRingPacked := TRUE;
			END_IF
		END_IF
	END_IF
END_FOR
GVL_Motion.fRingFreeFlowVel := _fRingVff;
GVL_Motion.bRingPacked := _bRingPacked;
