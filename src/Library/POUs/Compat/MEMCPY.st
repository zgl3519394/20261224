// PATH: _root/Device/Plc Logic/Application/Library/POUs/Compat/MEMCPY
// === DECLARATION ===
FUNCTION MEMCPY:UDINT
VAR_INPUT destAddr:POINTER TO BYTE;srcAddr:POINTER TO BYTE;n:UDINT;END_VAR
// === IMPLEMENTATION ===
SysMem.SysMemCpy(destAddr,srcAddr,n);MEMCPY:=n;
