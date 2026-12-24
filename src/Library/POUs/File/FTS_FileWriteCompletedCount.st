// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FTS_FileWriteCompletedCount
// === DECLARATION ===
FUNCTION FTS_FileWriteCompletedCount:UDINT
VAR_INPUT xDone,xError:BOOL;requested:UDINT;END_VAR
// === IMPLEMENTATION ===
// CAA无实际字节数输出；仅成功完成时确认启动请求量，绝不把错误/部分写报成已写。
FTS_FileWriteCompletedCount:=0;
IF xDone AND NOT xError THEN FTS_FileWriteCompletedCount:=requested;END_IF
