// PATH: _root/Device/Plc Logic/Application/DUTs/FTS_typ/hmi_state_typ
// === DECLARATION ===
TYPE hmi_state_typ :
STRUCT
	axis_position :DINT;//动子位置
	axis_error_id : UINT;//报错代码
	axis_road_id : UINT;//动子所在roadID
END_STRUCT
END_TYPE

