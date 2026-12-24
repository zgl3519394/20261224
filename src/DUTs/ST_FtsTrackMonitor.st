// PATH: _root/Device/Plc Logic/Application/DUTs/ST_FtsTrackMonitor
// === DECLARATION ===
{attribute 'pack_mode' := '1'}
TYPE ST_FtsTrackMonitor :
STRUCT
    state : UINT;
    error_id : UINT;
    init_state : UINT;
    mover_count : UINT;
    lane_count : UINT;
    error_node : INT;
END_STRUCT
END_TYPE
