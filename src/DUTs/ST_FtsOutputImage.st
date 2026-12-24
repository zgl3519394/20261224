// PATH: _root/Device/Plc Logic/Application/DUTs/ST_FtsOutputImage
// === DECLARATION ===
{attribute 'pack_mode' := '1'}
TYPE ST_FtsOutputImage :
STRUCT
    RxPDO : ARRAY[1..1000] OF ST_FtsRxPdo;
    TxPDO : ARRAY[1..1000] OF ST_FtsTxPdo;
END_STRUCT
END_TYPE
