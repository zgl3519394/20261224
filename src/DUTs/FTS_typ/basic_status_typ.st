// PATH: _root/Device/Plc Logic/Application/DUTs/FTS_typ/basic_status_typ
// === DECLARATION ===
TYPE basic_status_typ :
STRUCT
	ErrorID : UDINT; (*ErrorID of any occured error*)
	MonitorStatus :UDINT;
	(*bit0: 1-in torque 0-not in torque
	  bit1: 1-mover inactive 0 mover active
	  bit2: 1- neg limit active 0 neg limit inactive
	  bit3: 1- pos limit active 0 pos limit inactive
	  bit4: 1- anti-collision active
	  bit5: 1- low_velocity
	*)
	AxisStep : DINT;
	RoadID : UDINT;
	ActPosition : LREAL; (*actual position of the axis*)
	ActVelocity : LREAL; (*actual velocity of the axis*)
	ActModulePos : LREAL; (*actual velocity of the axis*)
END_STRUCT
END_TYPE

