// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FC_FrameFind
// === DECLARATION ===
// 返回 road 在框架中的段号，不存在返回 0
FUNCTION FC_FrameFind : UINT
VAR_IN_OUT CONSTANT
	stFrame: ST_McFrame;
END_VAR
VAR_INPUT
	nRoadId: UINT;
END_VAR
VAR
	_k: UINT;
END_VAR

// === IMPLEMENTATION ===
FC_FrameFind := 0;
IF nRoadId = 0 THEN
	RETURN;
END_IF
FOR _k := 1 TO MIN(stFrame.nSegCount, GVL_Motion.cMaxSeg) DO
	IF stFrame.aSeg[_k].nRoadId = nRoadId THEN
		FC_FrameFind := _k;
		RETURN;
	END_IF
END_FOR
