// PATH: _root/Device/Plc Logic/Application/ST_MotorStatus
// === DECLARATION ===
{attribute 'pack_mode' := '1'}
TYPE ST_MotorStatus :
STRUCT
    mover_id:UINT;
    padding16:UINT;
    padding32:UDINT;
    monitor:POINTER TO MoverMonitorInfo;
END_STRUCT
END_TYPE
