// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_TrafficManager/A_FindNeighbor
// === IMPLEMENTATION ===
// 输入 _i, _fSig, _stNF, _fActSi；输出 _j（0=无）与 _fSJ（邻居实际位置，路径坐标；反馈丢失的邻居为最后可信位置）
_j := 0;
_fSJ := 0;
_nR := _aObsRoad[_i];
_kSeg := FC_FrameFind(stFrame := _stNF, nRoadId := _nR);
IF _kSeg = 0 THEN
	RETURN;
END_IF
_nCnt := _aCount[_nR];
_nRk := _aRank[_i];
IF _stNF.bCyclic THEN
	IF _nCnt < 2 THEN
		RETURN;
	END_IF
	IF _fSig > 0 THEN
		IF _nRk >= _nCnt THEN _nK := 1; ELSE _nK := _nRk + 1; END_IF
	ELSE
		IF _nRk <= 1 THEN _nK := _nCnt; ELSE _nK := _nRk - 1; END_IF
	END_IF
	_j := _aList[_nR, _nK];
	_fLen := _stNF.fPeriod;
	IF _fSig > 0 THEN
		_fD := FTS_ModAbs(_aObsX[_j] - _aObsX[_i], _fLen);
	ELSE
		_fD := FTS_ModAbs(_aObsX[_i] - _aObsX[_j], _fLen);
	END_IF
	_fSJ := _fActSi + _fSig * _fD;
	RETURN;
END_IF
// 同一 road
_fDirP := _fSig * _stNF.aSeg[_kSeg].fSign;
IF _fDirP > 0 THEN
	IF _nRk < _nCnt THEN
		_j := _aList[_nR, _nRk + 1];
	END_IF
ELSE
	IF _nRk > 1 THEN
		_j := _aList[_nR, _nRk - 1];
	END_IF
END_IF
IF _j <> 0 THEN
	_fSJ := _stNF.aSeg[_kSeg].fOffset + _stNF.aSeg[_kSeg].fSign * _aObsX[_j];
	RETURN;
END_IF
// 相邻段（经连接）
IF _fSig > 0 THEN
	_fBound := _stNF.aSeg[_kSeg].fSMax;
ELSE
	_fBound := _stNF.aSeg[_kSeg].fSMin;
END_IF
FOR _nIter := 1 TO GVL_Motion.cMaxSeg DO
	_kNext := 0;
	FOR _k := 1 TO MIN(_stNF.nSegCount, GVL_Motion.cMaxSeg) DO
		IF _k <> _kSeg THEN
			IF _fSig > 0 AND ABS(_stNF.aSeg[_k].fSMin - _fBound) < 1.0E-3 THEN
				_kNext := _k;
			ELSIF _fSig < 0 AND ABS(_stNF.aSeg[_k].fSMax - _fBound) < 1.0E-3 THEN
				_kNext := _k;
			END_IF
		END_IF
	END_FOR
	IF _kNext = 0 THEN
		RETURN;
	END_IF
	_nR2 := _stNF.aSeg[_kNext].nRoadId;
	IF _aCount[_nR2] > 0 THEN
		IF (_fSig > 0) = (_stNF.aSeg[_kNext].fSign > 0) THEN
			_nK := 1;
		ELSE
			_nK := _aCount[_nR2];
		END_IF
		_j := _aList[_nR2, _nK];
		IF _j = _i THEN
			_j := 0;
			RETURN;
		END_IF
		_fSJ := _stNF.aSeg[_kNext].fOffset + _stNF.aSeg[_kNext].fSign * _aObsX[_j];
		RETURN;
	END_IF
	_kSeg := _kNext;
	IF _fSig > 0 THEN
		_fBound := _stNF.aSeg[_kNext].fSMax;
	ELSE
		_fBound := _stNF.aSeg[_kNext].fSMin;
	END_IF
END_FOR
