// PATH: _root/Device/Plc Logic/Application/DUTs/ST_FtsInputImage
// === DECLARATION ===
{attribute 'pack_mode' := '1'}
TYPE ST_FtsInputImage :
STRUCT
    TxPDO : ARRAY[1..1000] OF ST_FtsTxPdo;
    precise_pos_direct : ARRAY[1..1000] OF UINT;
END_STRUCT
END_TYPE
