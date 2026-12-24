// PATH: _root/Device/Plc Logic/Application/ST_MotorRoadCommand
// === DECLARATION ===
{attribute 'pack_mode' := '1'}
TYPE ST_MotorRoadCommand :
STRUCT
    road_id:UINT;
    padding:UINT;
    cmd:DINT;
END_STRUCT
END_TYPE
