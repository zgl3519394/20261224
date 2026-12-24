// PATH: _root/Device/Plc Logic/Application/ST_MotorSdoRequest
// === DECLARATION ===
{attribute 'pack_mode' := '1'}
TYPE ST_MotorSdoRequest :
STRUCT
    slave_addr : UINT;
    index : UINT;
    subindex : UINT;
    data_len : UINT;
    data : UDINT;
END_STRUCT
END_TYPE
