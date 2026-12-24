// PATH: _root/Device/Plc Logic/Application/ST_MotorAxisCmd
// === DECLARATION ===
{attribute 'pack_mode' := '1'}
TYPE ST_MotorAxisCmd :
STRUCT
    mover_id:UINT;
    torque:INT;
    position:DINT;
    velocity:DINT;
    road_id:UDINT;
END_STRUCT
END_TYPE
