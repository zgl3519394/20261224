// PATH: _root/Device/Plc Logic/Application/GVLs/GVL_FTS_Status
// === DECLARATION ===
{attribute 'qualified_only'}
{attribute 'linkalways'}
VAR_GLOBAL
    {attribute 'symbol' := 'readwrite'}
    Outputs : ST_MotorOutputs;
    {attribute 'symbol' := 'readwrite'}
    LineMonitor : ST_FtsLineMonitor;
    {attribute 'symbol' := 'readwrite'}
    TrackAlarm : ST_FtsAlarm;
    {attribute 'symbol' := 'readwrite'}
    LaneAlarm : ST_FtsAlarm;
    {attribute 'symbol' := 'readwrite'}
    MoverAlarm : ST_FtsAlarm;
    {attribute 'symbol' := 'readwrite'}
    FerryAlarm : ST_FtsAlarm;
END_VAR
