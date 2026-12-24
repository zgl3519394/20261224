// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_OnlineGenerator/A_Filter
// === IMPLEMENTATION ===
// 窗口只在静止且稳定时切换，避免设定值跳变
_nWinReq := LIMIT(UINT#1, nWindowSize, GVL_Motion.cMaxWin);
IF _nWinReq <> _nWin AND _fV = 0 AND _nSettle >= _nWin THEN
	_nWin := _nWinReq;
	M_ResetFilter(fVal := _fS);
END_IF
IF _fS = _fSLastFilt THEN
	IF _nSettle < 16#FFFFFFF THEN
		_nSettle := _nSettle + 1;
	END_IF
ELSE
	_nSettle := 0;
END_IF
_fSLastFilt := _fS;

_fBufSum := _fBufSum + _fS - _aBuf[_nBufIdx];
_aBuf[_nBufIdx] := _fS;
_nBufIdx := _nBufIdx + 1;
IF _nBufIdx >= _nWin THEN
	_nBufIdx := 0;
END_IF
_nResum := _nResum + 1;
IF _nResum >= 4096 THEN
	// 定期重新求和，消除累加舍入误差
	_nResum := 0;
	_fBufSum := 0;
	FOR _i := 0 TO _nWin - 1 DO
		_fBufSum := _fBufSum + _aBuf[_i];
	END_FOR
END_IF
_fOutSPrev := _fOutS;
IF _nSettle >= _nWin THEN
	_fOutS := _fS;
ELSE
	_fOutS := _fBufSum / UINT_TO_LREAL(_nWin);
END_IF
_fOutVPrev := _fOutV;
_fOutV := (_fOutS - _fOutSPrev) / _dt;
_fOutA := (_fOutV - _fOutVPrev) / _dt;
