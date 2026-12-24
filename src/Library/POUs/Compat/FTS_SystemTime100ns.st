// PATH: _root/Device/Plc Logic/Application/Library/POUs/Compat/FTS_SystemTime100ns
// === DECLARATION ===
FUNCTION FTS_SystemTime100ns:ULINT
VAR stamp:ULINT;result:UDINT;END_VAR
// === IMPLEMENTATION ===
result:=SysTimeRtc.SysTimeRtcHighResGet(stamp);
GVL_Platform24.lastTimeResult:=result;
IF result=0 THEN FTS_SystemTime100ns:=stamp*ULINT#10000+ULINT#116444736000000000;
ELSE FTS_SystemTime100ns:=0;END_IF
