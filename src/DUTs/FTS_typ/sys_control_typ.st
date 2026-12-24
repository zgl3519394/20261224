// PATH: _root/Device/Plc Logic/Application/DUTs/FTS_typ/sys_control_typ
// === DECLARATION ===
TYPE sys_control_typ :
STRUCT
	Command : sys_command_typ; (*command structure*)
	Para : sys_para_typ;
	Status : sys_status_typ;
END_STRUCT
END_TYPE

