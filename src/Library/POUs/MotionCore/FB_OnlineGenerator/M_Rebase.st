// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_OnlineGenerator/M_Rebase
// === DECLARATION ===
// 运动坐标系切换时的坐标换算：所有以路径坐标表示的状态 s' = fC + fSigma * s（fSigma = +1 或 -1）。
// 本周期的屏障和实际位置是交通管理器按旧坐标系给的，也一并换算，下一周期起它按新坐标系给出
METHOD M_Rebase
VAR_INPUT
	fC: LREAL;
	fSigma: LREAL;
END_VAR
VAR
	_k: UINT;
	_fTmp: LREAL;
END_VAR

// === IMPLEMENTATION ===
_fS := fC + fSigma * _fS;
_fV := fSigma * _fV;
_fVLast := fSigma * _fVLast;
_fA := fSigma * _fA;
_fTargetS := fC + fSigma * _fTargetS;
FOR _k := 0 TO GVL_Motion.cMaxWin - 1 DO
	_aBuf[_k] := fC + fSigma * _aBuf[_k];
END_FOR
_fBufSum := 0;
FOR _k := 0 TO _nWin - 1 DO
	_fBufSum := _fBufSum + _aBuf[_k];
END_FOR
_nResum := 0;
_fSLastFilt := fC + fSigma * _fSLastFilt;
_fOutS := fC + fSigma * _fOutS;
_fOutSPrev := fC + fSigma * _fOutSPrev;
_fOutV := fSigma * _fOutV;
_fOutVPrev := fSigma * _fOutVPrev;
_fOutA := fSigma * _fOutA;
stExt.stStatus.fActS := fC + fSigma * stExt.stStatus.fActS;
IF fSigma >= 0 THEN
	stExt.stStatus.fBarrierPos := fC + stExt.stStatus.fBarrierPos;
	stExt.stStatus.fBarrierNeg := fC + stExt.stStatus.fBarrierNeg;
ELSE
	// 方向翻转：原来的反向屏障变成正向屏障
	_nVelDirS := -_nVelDirS;
	_fTmp := stExt.stStatus.fBarrierPos;
	stExt.stStatus.fBarrierPos := fC - stExt.stStatus.fBarrierNeg;
	stExt.stStatus.fBarrierNeg := fC - _fTmp;
END_IF
