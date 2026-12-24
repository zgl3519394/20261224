// PATH: _root/Device/Plc Logic/Application/Library/DUTs/File/ST_MotionLogRecord
// === DECLARATION ===
TYPE ST_MotionLogRecord :
STRUCT
    timestamp100ns: ULINT;
    mask: DWORD;
    message: STRING(1024);
    argument: STRING(255);
END_STRUCT
END_TYPE

