// PATH: _root/Device/Plc Logic/Application/Library/GVLs/GVL_MotionLog
// === DECLARATION ===
{attribute 'qualified_only'}
VAR_GLOBAL CONSTANT
    Capacity: UINT := 1024;
END_VAR
VAR_GLOBAL
    enabled: BOOL := TRUE;
    lock: BOOL;
    records: ARRAY[0..1023] OF ST_MotionLogRecord;
    head: UINT;
    tail: UINT;
    count: UINT;
    droppedFull: UDINT;
    contentionSeen: BOOL; // Sticky: contention drops cannot safely share a counter.
END_VAR

