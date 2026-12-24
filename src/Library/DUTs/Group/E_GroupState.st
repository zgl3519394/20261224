// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Group/E_GroupState
// === DECLARATION ===
{attribute 'qualified_only' := ''}
{attribute 'strict' := ''}
TYPE E_GroupState :
(
	MC_GROUPSTATE_UNDEFINED := 0,
	MC_GROUPSTATE_DISABLED,
	MC_GROUPSTATE_STANDSTILL,
	MC_GROUPSTATE_ERRORSTOP,
	MC_GROUPSTATE_STOPPING,
	MC_GROUPSTATE_HOMING,
	MC_GROUPSTATE_MOVING
);
END_TYPE

