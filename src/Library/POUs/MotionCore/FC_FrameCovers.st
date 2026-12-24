// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FC_FrameCovers
// === DECLARATION ===
// stBig 是否包含 stSmall 的全部 road 且映射完全一致（用于判断能否不改状态地切换框架）
FUNCTION FC_FrameCovers : BOOL
VAR_IN_OUT CONSTANT
	stBig: ST_McFrame;
	stSmall: ST_McFrame;
END_VAR
VAR
	_k: UINT;
	_j: UINT;
END_VAR

// === IMPLEMENTATION ===
FC_FrameCovers := FALSE;
IF stBig.nSegCount = 0 OR stSmall.nSegCount = 0 OR stBig.bCyclic <> stSmall.bCyclic THEN
	RETURN;
END_IF
FOR _k := 1 TO MIN(stSmall.nSegCount, GVL_Motion.cMaxSeg) DO
	_j := FC_FrameFind(stFrame := stBig, nRoadId := stSmall.aSeg[_k].nRoadId);
	IF _j = 0 THEN
		RETURN;
	END_IF
	IF ABS(stBig.aSeg[_j].fOffset - stSmall.aSeg[_k].fOffset) > 1.0E-3 OR stBig.aSeg[_j].fSign <> stSmall.aSeg[_k].fSign THEN
		RETURN;
	END_IF
END_FOR
FC_FrameCovers := TRUE;
