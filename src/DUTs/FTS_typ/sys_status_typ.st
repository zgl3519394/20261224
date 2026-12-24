// PATH: _root/Device/Plc Logic/Application/DUTs/FTS_typ/sys_status_typ
// === DECLARATION ===
TYPE sys_status_typ :
STRUCT
	groupState : UINT;
	running_status : UINT;//1:运行中2暂停 3停止
END_STRUCT
END_TYPE

