// PATH: _root/Device/Plc Logic/Application/ST_MotorSwitchRoad
// === DECLARATION ===
{attribute 'pack_mode' := '1'}
TYPE ST_MotorSwitchRoad :
STRUCT
    mover_id:UINT;
    road_id:UINT;
    status:DINT;
END_STRUCT
END_TYPE
