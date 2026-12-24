// PATH: _root/Device/Plc Logic/Application/DUTs/ST_FtsAlarm
// === DECLARATION ===
{attribute 'pack_mode' := '1'}
TYPE ST_FtsAlarm :
STRUCT
    fault_message : ARRAY[0..9] OF ST_FtsFaultMessage;
END_STRUCT
END_TYPE
