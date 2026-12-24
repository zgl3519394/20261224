// PATH: _root/Device/Plc Logic/Application/DUTs/FTS_typ/hmi_run_status_typ
// === DECLARATION ===
TYPE hmi_run_status_typ :
STRUCT
	response_mode : UINT;//1:手动2：自动 3：维护
	running_status : UINT;//1:运行中2暂停 3停止
	NC1 :UINT;
	NC2 :UINT;
END_STRUCT
END_TYPE

