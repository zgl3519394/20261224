// PATH: _root/Device/Plc Logic/Application/DUTs/FTS_typ/basic_axisState_typ
// === DECLARATION ===
TYPE basic_axisState_typ :
STRUCT
	Disabled : BOOL; (*if set, axis is in state Disabled*)
	StandStill : BOOL; (*if set, axis is in state StandsStill*)
	Homing : BOOL; (*if set, axis is in state Homing*)
	Stopping : BOOL; (*if set, axis is in state Stopping*)
	DiscreteMotion : BOOL; (*if set, axis is in state DiscreteMotion*)
	ContinuousMotion : BOOL; (*if set, axis is in state ContinousMotion*)
	SynchronizedMotion : BOOL; (*if set, axis is in state SynchronizedMotion*)
	ErrorStop : BOOL; (*if set, axis is in state ErrorStop*)
END_STRUCT
END_TYPE

