// PATH: _root/Device/Plc Logic/Application/Library/DUTs/FTS/E_TrackType
// === DECLARATION ===
{attribute 'qualified_only' := ''}
{attribute 'strict' := ''}
TYPE E_TrackType :
(
	TRACKTYPE_NONE := 0,
	TRACKTYPE_FERRY := 1,
	TRACKTYPE_LINE := 2,
	TRACKTYPE_CIRCLE := 3,
	TRACKTYPE_FORK := 4
);
END_TYPE

