// PATH: _root/Device/Plc Logic/Application/SharedMemory/ST_ShmEcDiag
// === DECLARATION ===
TYPE ST_ShmEcDiag :
STRUCT
    SlaveCount : UINT;
    SlaveState : ARRAY[1..22] OF UINT; // EtherCAT wState in physical order
END_STRUCT
END_TYPE
