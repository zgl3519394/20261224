// PATH: _root/Device/Plc Logic/Application/DUTs/ST_MotorOutputs
// === DECLARATION ===
{attribute 'pack_mode' := '1'}
TYPE ST_MotorOutputs :
STRUCT
    actived_mover_count : UINT;
    road_period_pos : UDINT;
    line_type : UINT;
    state : UINT;
    init_state : UINT;
    config_mover_count : INT;
    init_progress : LREAL;
END_STRUCT
END_TYPE
