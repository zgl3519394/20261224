// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FC_FrameAttach
// === DECLARATION ===
// 在框架边界处挂接一条新 road。
//   nAtRoad/bAtRoadEnd : 框架内已有 road 及其连接端（必须位于框架边界）
//   nNewRoad/bNewRoadEnd: 新 road 及其连接端
FUNCTION FC_FrameAttach : BOOL
VAR_IN_OUT
	stFrame: ST_McFrame;
END_VAR
VAR_INPUT
	nAtRoad: UINT;
	bAtRoadEnd: BOOL;
	nNewRoad: UINT;
	fNewLength: LREAL;
	bNewRoadEnd: BOOL;
END_VAR
VAR
	_k: UINT;
	_fSB: LREAL;
	_fDelta: LREAL;
	_n: UINT;
END_VAR

// === IMPLEMENTATION ===
FC_FrameAttach := FALSE;
IF stFrame.bCyclic OR nNewRoad = 0 OR fNewLength <= 0 THEN
	RETURN;
END_IF
IF FC_FrameFind(stFrame := stFrame, nRoadId := nNewRoad) <> 0 THEN
	FC_FrameAttach := TRUE;   // 已在框架内
	RETURN;
END_IF
_k := FC_FrameFind(stFrame := stFrame, nRoadId := nAtRoad);
IF _k = 0 OR stFrame.nSegCount >= GVL_Motion.cMaxSeg THEN
	RETURN;
END_IF
IF bAtRoadEnd THEN
	_fSB := stFrame.aSeg[_k].fOffset + stFrame.aSeg[_k].fSign * stFrame.aSeg[_k].fLength;
ELSE
	_fSB := stFrame.aSeg[_k].fOffset;
END_IF
IF ABS(_fSB - stFrame.fSMax) < 1.0E-3 THEN
	_fDelta := 1;
ELSIF ABS(_fSB - stFrame.fSMin) < 1.0E-3 THEN
	_fDelta := -1;
ELSE
	RETURN;   // 连接端不在框架边界
END_IF
_n := stFrame.nSegCount + 1;
stFrame.aSeg[_n].nRoadId := nNewRoad;
stFrame.aSeg[_n].fLength := fNewLength;
IF NOT bNewRoadEnd THEN
	stFrame.aSeg[_n].fSign := _fDelta;
	stFrame.aSeg[_n].fOffset := _fSB;
ELSE
	stFrame.aSeg[_n].fSign := -_fDelta;
	stFrame.aSeg[_n].fOffset := _fSB + _fDelta * fNewLength;
END_IF
IF stFrame.aSeg[_n].fSign > 0 THEN
	stFrame.aSeg[_n].fSMin := stFrame.aSeg[_n].fOffset;
	stFrame.aSeg[_n].fSMax := stFrame.aSeg[_n].fOffset + fNewLength;
ELSE
	stFrame.aSeg[_n].fSMin := stFrame.aSeg[_n].fOffset - fNewLength;
	stFrame.aSeg[_n].fSMax := stFrame.aSeg[_n].fOffset;
END_IF
stFrame.nSegCount := _n;
stFrame.fSMin := MIN(stFrame.fSMin, stFrame.aSeg[_n].fSMin);
stFrame.fSMax := MAX(stFrame.fSMax, stFrame.aSeg[_n].fSMax);
FC_FrameAttach := TRUE;
