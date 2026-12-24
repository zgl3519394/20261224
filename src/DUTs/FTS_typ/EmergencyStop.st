// PATH: _root/Device/Plc Logic/Application/DUTs/FTS_typ/EmergencyStop
// === DECLARATION ===
{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EmergencyStop :
(
	WAIT_ESTOP_SIGN := 0,
	STOP_ALL_AXIS := 1,
	DISABLE_POWER := 2,
	CUT_OFF_MAIN_POWER :=3,
	WAIT_RESET_COMMAND :=99
);
END_TYPE

