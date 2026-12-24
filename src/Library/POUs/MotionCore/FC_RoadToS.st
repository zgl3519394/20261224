// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FC_RoadToS
// === DECLARATION ===
// road 本地坐标 -> 路径坐标 s。环形框架取离 fRefS 最近的展开值
FUNCTION FC_RoadToS : BOOL
VAR_IN_OUT CONSTANT
	stFrame: ST_McFrame;
END_VAR
VAR_INPUT
	nRoadId: UINT;
	fPos: LREAL;
	fRefS: LREAL;
END_VAR
VAR_OUTPUT
	fS: LREAL;
END_VAR
VAR
	_k: UINT;
	_fD: LREAL;
END_VAR

// === IMPLEMENTATION ===
FC_RoadToS := FALSE;
fS := fRefS;
_k := FC_FrameFind(stFrame := stFrame, nRoadId := nRoadId);
IF _k = 0 THEN
	RETURN;
END_IF
fS := stFrame.aSeg[_k].fOffset + stFrame.aSeg[_k].fSign * fPos;
IF stFrame.bCyclic AND stFrame.fPeriod > 0 THEN
	_fD := fS - fRefS;
	_fD := _fD - stFrame.fPeriod * FC_FloorL(_fD / stFrame.fPeriod + 0.5);
	fS := fRefS + _fD;
END_IF
FC_RoadToS := TRUE;
