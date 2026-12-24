// PATH: _root/Device/Plc Logic/Application/DUTs/FTS_typ/AxisStep_enum
// === DECLARATION ===
{attribute 'qualified_only'}
{attribute 'strict'}
TYPE AxisStep_enum :
(
	STATE_READY := 10, (*constant for a waiting step*)
	STATE_POWER_ON := 1, (*constant for the step in which the controller is switched on*)
	STATE_MOVE_VELOCITY := 16, (*constant for the step in which a movement with defiened velocity is started*)
	STATE_MOVE_ABSOLUTE := 14, (*constant for the step in which a movement to defiened position is started*)
	STATE_MOVE_ABSOLUTE_FORK := 18, 
	STATE_TORQUE_MODE := 51,
	STATE_SWITCH_TO_TORQUE_MODE := 52,
	STATE_SWITCH_TO_POSITION_MODE := 53,
	STATE_MOVE_ABSOLUTE_CA := 24, (*constant for the step in which a movement to defiened position is started*)
	STATE_MOVE_MODUIO := 19, 
	STATE_WAIT := 0, (*constant for a waiting step*)
	STATE_STOP := 11, (*constant for the step in which movements are stopped*)
	STATE_MOVE_ADDITIVE := 15, (*constant for the step in which a movement with defiened distance is started*)
	STATE_MOVE_ADDITIVE_CA := 25, (*constant for the step in which a movement with defiened distance is started*)
	STATE_HOME := 2, (*constant for the step in which the axis is homed*)
	STATE_ADD_GROUP := 3,(*constant for add axis to grop*)
	STATE_REMOVE_GROUP := 4,(*constant for deleter axis to grop*)
	STATE_ERROR_RESET  := 102, (*constant for the step in which the errors are reset*)
	STATE_ERROR_AXIS  := 100, (*constant for the axis error step*)
	STATE_ERROR  := 101, (*constant for the error step*)
	STATE_JOG_POSITIVE  := 12, (*constant for the step in which a positive jogging movement is executed*)
	STATE_JOG_NEGATIVE  := 13, (*constant for the step in which a negative jogging movement is executed*)
	STATE_HALT  := 17, (*constant for the step in which movements are stopped*)
	STATE_GEAR_START := 20, (*constant for the step in which the coupling is startet*)
	STATE_GEAR_STOP := 21,(*constant for the step in which the coupling is stopped*)
	STATE_GEAR_IN_POS := 22,
	STATE_MOVE_POS_START := 30,
	STATE_MOVE_POS_END := 31,
	STATE_MOVE_WAIT_INPOS := 32,
	STATE_MOVE_IDlE := 33
);
END_TYPE

