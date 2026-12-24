// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FC_FrameInit
// === DECLARATION ===
// 以单条 road 建立框架：s = p
FUNCTION FC_FrameInit : ST_McFrame
VAR_INPUT
	nRoadId: UINT;
	fLength: LREAL;
	bCyclic: BOOL;
END_VAR
VAR
	_stF: ST_McFrame;
END_VAR

// === IMPLEMENTATION ===
_stF.nSegCount := 1;
_stF.bCyclic := bCyclic AND fLength > 0;
_stF.fPeriod := fLength;
_stF.aSeg[1].nRoadId := nRoadId;
_stF.aSeg[1].fLength := fLength;
_stF.aSeg[1].fOffset := 0;
_stF.aSeg[1].fSign := 1;
_stF.aSeg[1].fSMin := 0;
_stF.aSeg[1].fSMax := fLength;
_stF.fSMin := 0;
_stF.fSMax := fLength;
IF _stF.bCyclic THEN
	_stF.fSMin := -GVL_Motion.cBig;
	_stF.fSMax := GVL_Motion.cBig;
END_IF
FC_FrameInit := _stF;
