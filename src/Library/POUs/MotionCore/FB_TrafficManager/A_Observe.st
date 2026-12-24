// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_TrafficManager/A_Observe
// === IMPLEMENTATION ===
FOR _i := 1 TO _n DO
	_refSt REF= GVL_Motion.aExt[_i].stStatus;
	IF _bDiagReset THEN
		_refSt.fFbIntervalMax := 0;
		_refSt.fTrackErrMax := 0;
		_refSt.fLostTimeMax := 0;
		_refSt.nLostEvents := 0;
	END_IF
	IF GVL_Motion.apAxis[_i] = 0 OR GVL_Motion.aExt[_i].stShared.nGenCycle <> GVL_Motion.nCoreCycle THEN
		// 该轴号没有登记，或上一周期没有被调用：不存在
		_aPresent[_i] := FALSE;
		_aObsInit[_i] := FALSE;
		_aLost[_i] := FALSE;
		_aLostProj[_i] := FALSE;
		_aLostTime[_i] := 0;
		_aTracked[_i] := FALSE;
		_refSt.bLost := FALSE;
		_refSt.fLostTime := 0;
		CONTINUE;
	END_IF
	_nR := GVL_Motion.apAxis[_i]^.stCodToNCParam.nRoadID;
	_aPresent[_i] := DWORD_TO_UDINT(GVL_Motion.apAxis[_i]^.stNcTOPLC.nAxisId) = _i AND _nR >= 1 AND _nR <= GVL_MC.cRoadNum;
	IF DWORD_TO_UDINT(GVL_Motion.apAxis[_i]^.stNcTOPLC.nAxisId) <> _i THEN
		// 不是动子：清除跟踪
		_aObsInit[_i] := FALSE;
		_aLost[_i] := FALSE;
		_aLostProj[_i] := FALSE;
		_aLostTime[_i] := 0;
	ELSIF NOT _aPresent[_i] THEN
		IF _bClear AND (nClearLostId = 0 OR nClearLostId = _i) THEN
			// 人工确认丢失的动子已移走
			_aObsInit[_i] := FALSE;
			_aLost[_i] := FALSE;
			_aLostProj[_i] := FALSE;
			_aLostTime[_i] := 0;
		ELSIF _aObsInit[_i] THEN
			// 反馈丢失：继续留在列表里作为障碍
			IF NOT _aLost[_i] THEN
				_aLost[_i] := TRUE;
				_aLostTime[_i] := 0;
				_aLostProj[_i] := FALSE;
				_refSt.nLostEvents := _refSt.nLostEvents + 1;
			END_IF
			_aLostTime[_i] := _aLostTime[_i] + _dt;
			IF NOT _aLostProj[_i] THEN
				// 宽限期内按它自己的规划推算位置（期望实际位置 = fLagTime 之前的输出），与邻居宽限期内按规划处理一致。
				// 若仍用丢失瞬间的旧位置排序：后车按规划跟近，宽限到期后急停越过旧位置，会被排到它前面，
				// 从而不再把它当障碍、重新起步撞上（环形仿真 S6：重叠 60 mm）
				_fLen := FC_RoadLength(stAxis := GVL_Motion.apAxis[_i]^, nRoadId := _aObsRoad[_i]);
				_bCyc := GVL_Motion.apAxis[_i]^.stAxisParam.stRoadParam.nSysType = 3 AND _fLen > 0;
				_refSh REF= GVL_Motion.aExt[_i].stShared;
				IF _refSh.bV2 AND _refSh.bEnabled THEN
					_nIdx := (_refSh.nHistIdx + GVL_Motion.cMaxLag - _nLag) MOD GVL_Motion.cMaxLag;
					_nIdx0 := (_nIdx + GVL_Motion.cMaxLag - 1) MOD GVL_Motion.cMaxLag;
					IF _refSh.aHistRoad[_nIdx] = _aObsRoad[_i] THEN
						_aObsX[_i] := _refSh.aHistPos[_nIdx];
						IF _bCyc THEN
							_aObsX[_i] := FTS_ModAbs(_aObsX[_i], _fLen);
						END_IF
						IF _refSh.aHistRoad[_nIdx0] = _aObsRoad[_i] THEN
							_aObsV[_i] := (_refSh.aHistPos[_nIdx] - _refSh.aHistPos[_nIdx0]) / _dt;
						END_IF
					END_IF
					_fDecL := _refSh.fDec;
				ELSE
					_fDecL := GVL_Motion.apAxis[_i]^.stAxisParam.stDynamicDefault.fDefaultDeceleration;
				END_IF
				IF _aLostTime[_i] >= GVL_Motion.stParam.fLostGraceTime THEN
					// 宽限到期：投影到最早可能的停止点（推算状态以急停减速度停下），此后冻结
					IF _fDecL <= 0 THEN
						_fDecL := 5000000;
					END_IF
					_fDecL := _fDecL * _fEmgRatio;
					IF _aObsV[_i] > 0 THEN
						_aObsX[_i] := _aObsX[_i] + FC_StopDist(fVel := _aObsV[_i], fDec := _fDecL, fDt := _dt);
					ELSIF _aObsV[_i] < 0 THEN
						_aObsX[_i] := _aObsX[_i] - FC_StopDist(fVel := -_aObsV[_i], fDec := _fDecL, fDt := _dt);
					END_IF
					IF _bCyc THEN
						_aObsX[_i] := FTS_ModAbs(_aObsX[_i], _fLen);
					END_IF
					_aObsV[_i] := 0;
					_aLostProj[_i] := TRUE;
				END_IF
			END_IF
		END_IF
	ELSE
		_fLen := FC_RoadLength(stAxis := GVL_Motion.apAxis[_i]^, nRoadId := _nR);
		_bCyc := GVL_Motion.apAxis[_i]^.stAxisParam.stRoadParam.nSysType = 3 AND _fLen > 0;
		_fRaw := GVL_Motion.apAxis[_i]^.stCodToNCParam.fActualPos;
		_fMeas := _fRaw;
		IF _bCyc THEN
			_fMeas := FTS_ModAbs(_fMeas, _fLen);
		END_IF
		IF NOT _aObsInit[_i] OR _aObsRoad[_i] <> _nR OR _aLost[_i] THEN
			// 新出现 / 跨 road / 丢失后重新出现：位置重置，速度尽量延续
			_fVKeep := 0;
			IF _aObsInit[_i] THEN
				IF _aObsRoad[_i] = _nR THEN
					// 同一 road 上重新出现：取丢失期间的平均速度
					_fD := _fMeas - _aObsX[_i];
					IF _bCyc THEN
						_fD := _fD - _fLen * FC_FloorL(_fD / _fLen + 0.5);
					END_IF
					_fVKeep := _fD / MAX(_aLostTime[_i] + _aFbAge[_i], _dt);
					IF _aLost[_i] AND GVL_Motion.aExt[_i].stShared.bV2 AND GVL_Motion.aExt[_i].stShared.bEnabled THEN
						// V2 动子丢失期间的位置是推算/投影值，平均速度无意义：用它自己的输出速度
						_fVKeep := GVL_Motion.aExt[_i].stShared.fOutVel;
					END_IF
				ELSIF GVL_Motion.aExt[_i].stShared.bV2 THEN
					// 跨 road：速度按该动子自身框架换算方向
					_k1 := FC_FrameFind(stFrame := GVL_Motion.aExt[_i].stShared.stFrame, nRoadId := _aObsRoad[_i]);
					_k2 := FC_FrameFind(stFrame := GVL_Motion.aExt[_i].stShared.stFrame, nRoadId := _nR);
					IF _k1 <> 0 AND _k2 <> 0 THEN
						_fVKeep := _aObsV[_i] * GVL_Motion.aExt[_i].stShared.stFrame.aSeg[_k1].fSign * GVL_Motion.aExt[_i].stShared.stFrame.aSeg[_k2].fSign;
					END_IF
				END_IF
			END_IF
			IF _aLost[_i] THEN
				_refSt.fLostTimeMax := MAX(_refSt.fLostTimeMax, _aLostTime[_i]);
			END_IF
			_aLost[_i] := FALSE;
			_aLostProj[_i] := FALSE;
			_aLostTime[_i] := 0;
			_aObsX[_i] := _fMeas;
			_aObsV[_i] := _fVKeep;
			_aObsRoad[_i] := _nR;
			_aObsInit[_i] := TRUE;
			_aLastRaw[_i] := _fRaw;
			_aFbAge[_i] := 0;
			_aChgAge[_i] := 0;
		ELSE
			_aFbAge[_i] := _aFbAge[_i] + _dt;
			_aChgAge[_i] := _aChgAge[_i] + _dt;
			_bChg := _fRaw <> _aLastRaw[_i];
			IF _bChg THEN
				// 诊断：运动中两次数值变化的间隔 ≈ 实际位置的更新周期
				IF ABS(_aObsV[_i]) > GVL_Motion.stParam.fLagEstMinVel THEN
					_refSt.fFbIntervalMax := MAX(_refSt.fFbIntervalMax, _aChgAge[_i]);
				END_IF
				_aChgAge[_i] := 0;
			END_IF
			_fXp := _aObsX[_i] + _aObsV[_i] * _dt;
			// 新采样：数值变化，或不变已超过 fFbStaleTime（视为真实静止/堵转）。fFbStaleTime=0 时每周期都是新采样
			_bNew := _bChg OR (_aFbAge[_i] > GVL_Motion.stParam.fFbStaleTime + 0.5 * _dt);
			IF _bNew THEN
				_fTau := MAX(_aFbAge[_i], _dt);
				_fRes := _fMeas - _fXp;
				IF _bCyc THEN
					_fRes := _fRes - _fLen * FC_FloorL(_fRes / _fLen + 0.5);
				END_IF
				_aObsX[_i] := _fXp + _fAlpha * _fRes;
				_aObsV[_i] := _aObsV[_i] + _fBeta / _fTau * _fRes;
				_aLastRaw[_i] := _fRaw;
				_aFbAge[_i] := 0;
			ELSE
				// 同一个旧值：只预测，不校正
				_aObsX[_i] := _fXp;
			END_IF
			IF _bCyc THEN
				_aObsX[_i] := FTS_ModAbs(_aObsX[_i], _fLen);
			END_IF
		END_IF
	END_IF
	_aTracked[_i] := _aObsInit[_i] AND (_aPresent[_i] OR _aLost[_i]);
	_refSt.bLost := _aLost[_i];
	_refSt.fLostTime := _aLostTime[_i];
	_refSt.fFbAge := _aChgAge[_i];
END_FOR
