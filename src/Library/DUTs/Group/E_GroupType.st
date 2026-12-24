// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Group/E_GroupType
// === DECLARATION ===
{attribute 'qualified_only' := ''}
{attribute 'strict' := ''}
TYPE E_GroupType :
(
	GROUPTYPE_NONE := 0,
	///一个出力
	GROUPTYPE_ONEFORCE := 1,
	///共同出力
	GROUPTYPE_ALLFORCE := 2
);
END_TYPE

