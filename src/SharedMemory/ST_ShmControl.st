// PATH: _root/Device/Plc Logic/Application/SharedMemory/ST_ShmControl
// === DECLARATION ===
TYPE ST_ShmControl :
STRUCT
    BasicControl : ARRAY[1..Config.MAX_MOVER] OF basic_typ;
    BasicStatus : ARRAY[1..Config.MAX_MOVER] OF basic_feedback_typ;
    TransferBasicControl : ARRAY[1..Config.MAX_TRANSFER] OF basic_typ;
    TransferBasicStatus : ARRAY[1..Config.MAX_TRANSFER] OF basic_feedback_typ;
    SysControl : sys_control_typ;
    TrackService : track_sevice_typ;
END_STRUCT
END_TYPE
