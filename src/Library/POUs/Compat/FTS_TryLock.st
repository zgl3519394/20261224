// PATH: _root/Device/Plc Logic/Application/Library/POUs/Compat/FTS_TryLock
// === DECLARATION ===
FUNCTION FTS_TryLock:BOOL
VAR_INPUT pLock:POINTER TO BOOL;END_VAR
VAR result:UDINT;END_VAR
// === IMPLEMENTATION ===
// 一次原子字节位操作；不等待、不扩展BOOL存储，不对BOOL执行DWORD原子访问。
result:=SysCpuHandling.SysCpuTestAndSetBit(pLock,SIZEOF(BOOL),0,DINT#1);
GVL_Platform24.lastAtomicResult:=result;
FTS_TryLock:=(result=0);
