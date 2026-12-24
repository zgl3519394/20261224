// PATH: _root/Device/Plc Logic/Application/DUTs/FTS_typ/track_service_status_typ
// === DECLARATION ===
TYPE track_service_status_typ :
STRUCT
	scan_status : UINT;
	delete_status : UINT;
	error_id : UINT;
	nc1 : UINT;
	mover_id : ARRAY[0..9] OF UINT;
	nc2 : UINT;
	nc3 :UINT;
END_STRUCT
END_TYPE

