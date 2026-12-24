// PATH: _root/Device/Plc Logic/Application/DUTs/FTS_typ/hmi_parameter_typ
// === DECLARATION ===
TYPE hmi_parameter_typ :
STRUCT
	control_moverID : UINT;
	road_id : UINT;
	control_mode : UINT;
	direct : INT;
	velocity : DINT; (*velocity for MoveVelocity-Command*)
	acceleration : DINT; (*acceleration for commanded movements*)
	deceleration : DINT; (*deceleration for commanded movements*)
	jogVelocity : DINT; (*velocity for jogging movement*)
	halt_dec : DINT;//用于安全停机的减速度
	stop_dec : DINT;//用于安全停机的减速度
	home_position : DINT;
	postion : DINT;
	gap : DINT;
	distance : DINT;
END_STRUCT
END_TYPE

