// PATH: _root/Device/Plc Logic/Application/SharedMemory/ST_ShmHeader
// === DECLARATION ===
TYPE ST_ShmHeader :
STRUCT
    LayoutId : UDINT;
    TotalBytes : UDINT;
    Ready : UDINT;
    MonitorSeq : UDINT;
    MoverCapacity : UINT;
    TransferCapacity : UINT;
    ActiveMovers : UINT;
    RuntimeReady : BOOL;
    Reserved : BYTE;
    ControlOffset : UDINT;
    HItfOffset : UDINT;
    MonitorOffset : UDINT;
    EcOffset : UDINT;
END_STRUCT
END_TYPE
