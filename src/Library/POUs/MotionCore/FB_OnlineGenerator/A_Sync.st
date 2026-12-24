// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_OnlineGenerator/A_Sync
// === IMPLEMENTATION ===
// 去使能/未初始化：设定值跟随实际位置；使能静止时检测外部改写位置、摆渡结束后回到单 road 框架
IF NOT stAxis.stAxisStatus.bEnabled OR NOT _bInit THEN
	_nRoad := stAxis.stCodToNCParam.nRoadID;
	IF _nRoad >= 1 AND _nRoad <= GVL_MC.cRoadNum THEN
		_fLen := FC_RoadLength(stAxis := stAxis, nRoadId := _nRoad);
		_bNewFrame := FALSE;
		IF _stFrame.nSegCount <> 1 OR _stFrame.aSeg[1].nRoadId <> _nRoad OR _stFrame.aSeg[1].fLength <> _fLen THEN
			_stFrame := FC_FrameInit(nRoadId := _nRoad, fLength := _fLen, bCyclic := (stAxis.stAxisParam.stRoadParam.nSysType = 3));
			_bNewFrame := TRUE;
		END_IF
		IF _stFrame.bCyclic THEN
			IF _bInit AND NOT _bNewFrame THEN
				// 已初始化：取离上一路径坐标最近的展开值。
				// 去使能时设定值可能已过接缝（圈数 +1）而实际位置还没过，用 圈数*环长+取模 会多出整整一圈
				_fDS := FTS_ModAbs(stAxis.stCodToNCParam.fActualPos, _fLen) - FTS_ModAbs(_fS, _fLen);
				_fDS := _fDS - _fLen * FC_FloorL(_fDS / _fLen + 0.5);
				_fS := _fS + _fDS;
			ELSE
				_fS := _fRingTurns * _fLen + FTS_ModAbs(stAxis.stCodToNCParam.fActualPos, _fLen);
			END_IF
		ELSE
			_fS := stAxis.stCodToNCParam.fActualPos;
		END_IF
		_bInit := TRUE;
	END_IF
	_fV := 0;
	_fVLast := 0;
	_fA := 0;
	_bSAct := FALSE;
	// 窗口在第一次运动之前就生效：否则使能当周期即锁存指令时会一直以窗口 1 运行，
	// 与邻居窗口不同，"同窗口滑动平均保持间距下界"不再成立（环形仿真中出现 3.7 mm 重叠）
	_nWin := LIMIT(UINT#1, nWindowSize, GVL_Motion.cMaxWin);
	M_ResetFilter(fVal := _fS);
	// 使能后的第一个周期保持静止：交通管理器此时还把本动子当作未使能，屏障是"无限远"，下一周期才有真实屏障
	_bHoldOneCycle := TRUE;
	IF _bCmdActive THEN
		stExt.stStatus.nAbortSeq := _nLatchedSeq;
	END_IF
	_bCmdActive := FALSE;
	// 邮箱里还没锁存的指令（下发后、锁存前轴被去使能）：在这里丢弃并报中止。
	// 否则它一直留在邮箱里，重新使能后的第一个周期会被 A_Latch 锁存，动子自行起动
	_nEnd := stExt.stCmd.nSeqEnd;
	IF _nEnd <> _nLatchedSeq AND _nEnd = stExt.stCmd.nSeqBegin THEN
		_nLatchedSeq := _nEnd;
		stExt.stStatus.nLatchedSeq := _nEnd;
		stExt.stStatus.nAbortSeq := _nEnd;
	END_IF
	_bEmg := FALSE;
	_bLimited := FALSE;
	_bInVel := FALSE;
	RETURN;
END_IF

IF NOT _bCmdActive AND _fV = 0 AND _nSettle >= _nWin THEN
	// 外部改写位置（FTS_MCSetPosition / FTS_McHome 写 stNcTOPLC.fActPos）
	IF ABS(stAxis.stNcTOPLC.fActPos - _fLastWrittenPos) > GVL_Motion.stParam.fExtSetEps
	   OR (stAxis.stNcTOPLC.nCuRoadID <> _nLastWrittenRoad AND stAxis.stNcTOPLC.nCuRoadID <> 0) THEN
		_nRoad := stAxis.stNcTOPLC.nCuRoadID;
		IF _nRoad < 1 OR _nRoad > GVL_MC.cRoadNum THEN
			_nRoad := stAxis.stCodToNCParam.nRoadID;
		END_IF
		IF _nRoad >= 1 AND _nRoad <= GVL_MC.cRoadNum THEN
			_fLen := FC_RoadLength(stAxis := stAxis, nRoadId := _nRoad);
			_stFrame := FC_FrameInit(nRoadId := _nRoad, fLength := _fLen, bCyclic := (stAxis.stAxisParam.stRoadParam.nSysType = 3));
			_fS := stAxis.stNcTOPLC.fActPos;
			M_ResetFilter(fVal := _fS);
			_bHoldOneCycle := TRUE;
		END_IF
	END_IF
	// 摆渡完成后，静止时回到当前 road 的单段框架
	IF _stFrame.nSegCount > 1 THEN
		FC_SToRoad(stFrame := _stFrame, fS := _fS, nDirHint := 0, nRoadId => _nRoad, fPos => _fRawPos, fSegSign => _fSegSignTmp);
		_fLen := FC_RoadLength(stAxis := stAxis, nRoadId := _nRoad);
		_stFrame := FC_FrameInit(nRoadId := _nRoad, fLength := _fLen, bCyclic := FALSE);
		_fS := _fRawPos;
		M_ResetFilter(fVal := _fS);
		_bHoldOneCycle := TRUE;
	END_IF
END_IF
