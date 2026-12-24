// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_McCmdHandle/M_CoreAlive
// === DECLARATION ===
METHOD M_CoreAlive : BOOL

// === IMPLEMENTATION ===
IF GVL_Motion.nCoreCycle <> _nLastCore THEN
	_nLastCore := GVL_Motion.nCoreCycle;
	_nCoreStale := 0;
ELSIF _nCoreStale < 1000 THEN
	_nCoreStale := _nCoreStale + 1;
END_IF
M_CoreAlive := _nCoreStale < 20;
