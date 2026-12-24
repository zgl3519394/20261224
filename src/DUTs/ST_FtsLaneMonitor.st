// PATH: _root/Device/Plc Logic/Application/DUTs/ST_FtsLaneMonitor
// === DECLARATION ===
{attribute 'pack_mode' := '1'}
TYPE ST_FtsLaneMonitor :
STRUCT
    id : UINT;
    communication_state : UINT;
    first_state : UINT;
    first_error_id : UINT;
    second_state : UINT;
    second_error_id : UINT;
    physics_type : UINT;
    reserved : UINT;
END_STRUCT
END_TYPE
