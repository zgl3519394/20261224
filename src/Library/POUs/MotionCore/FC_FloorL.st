// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FC_FloorL
// === DECLARATION ===
FUNCTION FC_FloorL : LREAL
VAR_INPUT
	fX: LREAL;
END_VAR
VAR
	_fT: LREAL;
END_VAR

// === IMPLEMENTATION ===
_fT := FTS_LTrunc(fX);
IF fX < 0 AND _fT <> fX THEN
	_fT := _fT - 1;
END_IF
FC_FloorL := _fT;
