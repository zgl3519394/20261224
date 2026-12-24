// PATH: _root/Device/Plc Logic/Application/Library/GVLs/GVL_FTSJsonPaths
// === DECLARATION ===
{attribute 'qualified_only'}
VAR_GLOBAL
	enableCanonicalRedirect:BOOL:=FALSE;
	configRoot:STRING(175):='./config_files/';
	ioLock:BOOL:=FALSE;
	ioLockSeq:UDINT:=0;
END_VAR
