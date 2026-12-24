// PATH: _root/Device/Plc Logic/Application/DUTs/ST_FtsLineMonitor
// === DECLARATION ===
{attribute 'pack_mode' := '1'}
TYPE ST_FtsLineMonitor :
STRUCT
    track_monitor_info : ST_FtsTrackMonitor;
    lane_monitor_info : ARRAY[0..999] OF ST_FtsLaneMonitor;
    mover_monitor_info : ARRAY[0..255] OF MoverMonitorInfo;
END_STRUCT
END_TYPE
