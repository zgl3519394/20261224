// PATH: _root/Device/Plc Logic/Application/GVLs/GVL_FTS_PDO
// === DECLARATION ===
{attribute 'qualified_only'}
{attribute 'linkalways'}
VAR_GLOBAL
    {attribute 'symbol' := 'readwrite'}
    FTSInput : ST_FtsInputImage;
    {attribute 'symbol' := 'readwrite'}
    FTSOutput : ST_FtsOutputImage;
END_VAR
