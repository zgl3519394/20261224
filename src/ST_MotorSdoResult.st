// PATH: _root/Device/Plc Logic/Application/ST_MotorSdoResult
// === DECLARATION ===
{attribute 'pack_mode' := '1'}
TYPE ST_MotorSdoResult :
STRUCT
    state : UDINT;
    error_id : UDINT;
    data : UDINT;
END_STRUCT
END_TYPE
