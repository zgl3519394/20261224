// PATH: _root/Device/Plc Logic/Application/SharedMemory/ST_FTS_SharedMemory
// === DECLARATION ===
TYPE ST_FTS_SharedMemory :
STRUCT
    Header : ST_ShmHeader;
    Control : ST_ShmControl;
    HItf : ST_ShmHItf;
    LineMonitor : ST_FtsLineMonitor;
    EcDiag : ST_ShmEcDiag;
END_STRUCT
END_TYPE
