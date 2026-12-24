// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FTS_ReadDisposition
// === DECLARATION ===
FUNCTION FTS_ReadDisposition:UINT
VAR_INPUT used,received,capacity:UDINT;END_VAR
// === IMPLEMENTATION ===
// 0继续；1达到容量需探测；2 EOF；3不合法大小。先减后比以避免加法溢出。
IF used>capacity THEN FTS_ReadDisposition:=3;
ELSIF received>capacity-used THEN FTS_ReadDisposition:=3;
ELSIF received=0 THEN FTS_ReadDisposition:=2;
ELSIF received=capacity-used THEN FTS_ReadDisposition:=1;
ELSE FTS_ReadDisposition:=0;END_IF
