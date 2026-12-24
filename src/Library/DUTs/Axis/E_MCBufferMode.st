// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Axis/E_MCBufferMode
// === DECLARATION ===
{attribute 'qualified_only' := ''}
{attribute 'strict' := ''}
TYPE E_MCBufferMode :
(
	ABORTING := 0,
	BUFFERED,
	BLENDING_LOW,
	BLENDING_PREVIOUS,
	BLENDING_NEXT,
	BLENDING_HIGH
);
END_TYPE

