// PATH: _root/Device/Plc Logic/Application/ST_MotorPower
// === DECLARATION ===
{attribute 'pack_mode' := '1'}
TYPE ST_MotorPower :
STRUCT
    mover_id:UINT;
    padding:UINT;
    power:DINT;
END_STRUCT
END_TYPE
