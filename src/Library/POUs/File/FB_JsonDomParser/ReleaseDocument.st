// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_JsonDomParser/ReleaseDocument
// === DECLARATION ===
METHOD ReleaseDocument:BOOL
// === IMPLEMENTATION ===
ReleaseDocument:=FALSE;IF _state<>0 THEN lastAccessError:=UDINT_TO_DINT(UDINT#16#80041008);RETURN;END_IF
_discarded:=ReleaseOwnedDom();IF NOT _discarded THEN RETURN;END_IF
IF _buffer<>0 THEN
 _freeResult:=SysMem.SysMemFreeData('FTS_JSON',_buffer);
 IF _freeResult<>0 THEN _error:=UDINT_TO_DINT(UDINT#16#80041007);lastError:=_error;RETURN;END_IF
 allocatedBytes:=allocatedBytes-_bufferCap;_buffer:=0;_bufferCap:=0;bufferFrees:=bufferFrees+1;
END_IF
hasBuffer:=FALSE;ReleaseDocument:=TRUE;
