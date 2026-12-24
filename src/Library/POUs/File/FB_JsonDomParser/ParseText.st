// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_JsonDomParser/ParseText
// === DECLARATION ===
METHOD ParseText:BOOL
VAR_INPUT text:STRING(4095);END_VAR
VAR n:UDINT;p:POINTER TO BYTE;END_VAR
// === IMPLEMENTATION ===
ParseText:=FALSE;
IF _state<>0 THEN lastAccessError:=UDINT_TO_DINT(UDINT#16#80041008);RETURN;END_IF
_error:=0;_discarded:=ReleaseOwnedDom();IF NOT _discarded THEN lastError:=_error;RETURN;END_IF
p:=ADR(text);n:=0;WHILE (n<4095) AND_THEN (p[n]<>0) DO n:=n+1;END_WHILE
IF EnsureBuffer(n+1) THEN
 SysMem.SysMemCpy(_buffer,p,n);_buffer[n]:=0;ParseText:=ParseBuffer(n);
END_IF
bytesRead:=n;hasBuffer:=_buffer<>0;lastError:=_error;
