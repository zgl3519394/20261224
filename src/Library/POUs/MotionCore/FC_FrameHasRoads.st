// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FC_FrameHasRoads
// === DECLARATION ===
// stFrame 是否包含 stReq 的全部 road（映射可以不同）
FUNCTION FC_FrameHasRoads : BOOL
VAR_IN_OUT CONSTANT
	stFrame: ST_McFrame;
	stReq: ST_McFrame;
END_VAR
VAR
	_k: UINT;
END_VAR

// === IMPLEMENTATION ===
FC_FrameHasRoads := FALSE;
IF stFrame.nSegCount = 0 OR stReq.nSegCount = 0 OR stFrame.bCyclic <> stReq.bCyclic THEN
	RETURN;
END_IF
FOR _k := 1 TO MIN(stReq.nSegCount, GVL_Motion.cMaxSeg) DO
	IF FC_FrameFind(stFrame := stFrame, nRoadId := stReq.aSeg[_k].nRoadId) = 0 THEN
		RETURN;
	END_IF
END_FOR
FC_FrameHasRoads := TRUE;
