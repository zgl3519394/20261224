// PATH: _root/Device/Plc Logic/Application/MoverMonitorInfo
// === DECLARATION ===
{attribute 'pack_mode' := '1'}
TYPE MoverMonitorInfo :
STRUCT
    id:UINT;
    state:UINT;
    lane_id:UINT;
    road_id:UINT;
    current:INT;
    error_id:UINT;
    velocity:DINT;
    ex_status:UDINT;
    road_position:DINT;
END_STRUCT
END_TYPE
