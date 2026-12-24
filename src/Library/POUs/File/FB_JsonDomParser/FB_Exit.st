// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_JsonDomParser/FB_Exit
// === DECLARATION ===
METHOD FB_Exit:BOOL
VAR_INPUT bInCopyCode:BOOL;END_VAR
// === IMPLEMENTATION ===
// 在线变更复制时保留缓冲区所有权，由新实例接管同一稳定地址。
// FALSE返回值不阻止系统删除，不能把它当作退出锁。
FB_Exit:=TRUE;
IF bInCopyCode THEN RETURN;END_IF;
IF _hasIoLock THEN
 GVL_FTSJsonPaths.ioLock:=FALSE;
 _hasIoLock:=FALSE;
END_IF;
IF (_state=0) AND NOT ownsFileHandle THEN
 FB_Exit:=ReleaseDocument();
ELSE
 // 活跃I/O必须先由PrepareShutdown排空；不能释放后台仍可能写入的缓冲区。
 lastAccessError:=UDINT_TO_DINT(UDINT#16#80041008);FB_Exit:=FALSE;
END_IF;
