// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_MoverList/M_ClearList
// === DECLARATION ===
METHOD M_ClearList : BOOL

// === IMPLEMENTATION ===
MEMSET(destAddr:=ADR(List),fillByte:=0,n:=SIZEOF(List)); 
