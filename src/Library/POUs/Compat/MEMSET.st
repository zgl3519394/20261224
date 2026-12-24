// PATH: _root/Device/Plc Logic/Application/Library/POUs/Compat/MEMSET
// === DECLARATION ===
FUNCTION MEMSET:UDINT
VAR_INPUT 
	destAddr:POINTER TO BYTE;
	fillByte:BYTE;
	n:UDINT;
END_VAR
// === IMPLEMENTATION ===
SysMem.SysMemSet(destAddr, fillByte, n);

MEMSET:=n;
