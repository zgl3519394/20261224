// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Axis/E_ControlMode
// === DECLARATION ===
{attribute 'qualified_only' := ''}
{attribute 'strict' := ''}
TYPE E_ControlMode :
(
	CONTROLLER_MODE_UNDEFINED := 0,
	CONTROLLER_MODE_TORQUE := 1,
	CONTROLLER_MODE_VELOCITY := 2,
	CONTROLLER_MODE_POSITION := 3
);
END_TYPE

