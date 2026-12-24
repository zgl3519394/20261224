// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FC_SToRoad
// === DECLARATION ===
// 路径坐标 s -> road 本地坐标。位于两段交界处时按运动方向 nDirHint 选择即将进入的段
FUNCTION FC_SToRoad : BOOL
VAR_IN_OUT CONSTANT
	stFrame: ST_McFrame;
END_VAR
VAR_INPUT
	fS: LREAL;
	nDirHint: INT;
END_VAR
VAR_OUTPUT
	nRoadId: UINT;
	fPos: LREAL;
	fSegSign: LREAL;
END_VAR
VAR
	_k: UINT;
	_kSel: UINT;
	_fBest: LREAL;
	_fD: LREAL;
	_fTol: LREAL := 1.0E-6;
END_VAR

// === IMPLEMENTATION ===
FC_SToRoad := FALSE;
nRoadId := 0;
fPos := 0;
fSegSign := 1;
IF stFrame.nSegCount = 0 THEN
	RETURN;
END_IF
IF stFrame.bCyclic THEN
	nRoadId := stFrame.aSeg[1].nRoadId;
	fPos := fS;          // 环形输出保持展开坐标（与 V1 的 fActPos 一致）
	fSegSign := 1;
	FC_SToRoad := TRUE;
	RETURN;
END_IF
_kSel := 0;
FOR _k := 1 TO MIN(stFrame.nSegCount, GVL_Motion.cMaxSeg) DO
	IF fS >= stFrame.aSeg[_k].fSMin - _fTol AND fS <= stFrame.aSeg[_k].fSMax + _fTol THEN
		IF _kSel = 0 THEN
			_kSel := _k;
		ELSIF nDirHint > 0 AND ABS(fS - stFrame.aSeg[_k].fSMin) <= _fTol THEN
			_kSel := _k;   // 正向运动，处在交界点：进入下一段
		ELSIF nDirHint < 0 AND ABS(fS - stFrame.aSeg[_k].fSMax) <= _fTol THEN
			_kSel := _k;
		END_IF
	END_IF
END_FOR
IF _kSel = 0 THEN
	// 超出框架：取最近的段（返回 FALSE 供诊断）
	_fBest := GVL_Motion.cBig;
	FOR _k := 1 TO MIN(stFrame.nSegCount, GVL_Motion.cMaxSeg) DO
		_fD := MIN(ABS(fS - stFrame.aSeg[_k].fSMin), ABS(fS - stFrame.aSeg[_k].fSMax));
		IF _fD < _fBest THEN
			_fBest := _fD;
			_kSel := _k;
		END_IF
	END_FOR
	nRoadId := stFrame.aSeg[_kSel].nRoadId;
	fSegSign := stFrame.aSeg[_kSel].fSign;
	fPos := (fS - stFrame.aSeg[_kSel].fOffset) * fSegSign;
	RETURN;
END_IF
nRoadId := stFrame.aSeg[_kSel].nRoadId;
fSegSign := stFrame.aSeg[_kSel].fSign;
fPos := (fS - stFrame.aSeg[_kSel].fOffset) * fSegSign;
FC_SToRoad := TRUE;
