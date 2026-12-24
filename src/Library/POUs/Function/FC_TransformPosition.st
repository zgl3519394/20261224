// PATH: _root/Device/Plc Logic/Application/Library/POUs/Function/FC_TransformPosition
// === DECLARATION ===
FUNCTION FC_TransformPosition : LREAL
VAR_INPUT
	fOffset: LREAL;
	fPosition: LREAL;
END_VAR

// === IMPLEMENTATION ===
FC_TransformPosition:=fOffset+fPosition;
