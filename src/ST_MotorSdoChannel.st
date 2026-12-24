// PATH: _root/Device/Plc Logic/Application/ST_MotorSdoChannel
// === DECLARATION ===
{attribute 'pack_mode' := '1'}
TYPE ST_MotorSdoChannel :
STRUCT
    write_buffer : ARRAY[0..19] OF ST_MotorSdoRequest;
    write_state : ARRAY[0..19] OF ST_MotorSdoResult;
    read_buffer : ARRAY[0..19] OF ST_MotorSdoRequest;
    read_state : ARRAY[0..19] OF ST_MotorSdoResult;
END_STRUCT
END_TYPE
