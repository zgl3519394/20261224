// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_JsonDomParser/EnsureBuffer
// === DECLARATION ===
METHOD PRIVATE EnsureBuffer:BOOL
VAR_INPUT capacity:UDINT;END_VAR
VAR budget:UDINT;END_VAR
// === IMPLEMENTATION ===
EnsureBuffer:=FALSE;budget:=maxHeapBytes;IF budget>4194304 THEN budget:=4194304;END_IF
IF (_buffer<>0) AND (_bufferCap>=capacity) THEN EnsureBuffer:=TRUE;RETURN;END_IF
IF _buffer<>0 THEN
 _freeResult:=SysMem.SysMemFreeData('FTS_JSON',_buffer);
 IF _freeResult<>0 THEN _error:=UDINT_TO_DINT(UDINT#16#80041007);RETURN;END_IF
 allocatedBytes:=allocatedBytes-_bufferCap;_buffer:=0;_bufferCap:=0;bufferFrees:=bufferFrees+1;
END_IF
IF (allocatedBytes>budget) OR_ELSE (capacity>budget-allocatedBytes) THEN _error:=DINT#-2147024882;RETURN;END_IF
_buffer:=SysMem.SysMemAllocData('FTS_JSON',capacity,ADR(_allocResult));
IF _buffer=0 THEN _error:=DINT#-2147024882;hasBuffer:=FALSE;RETURN;END_IF
_bufferCap:=capacity;bufferAllocations:=bufferAllocations+1;allocatedBytes:=allocatedBytes+capacity;hasBuffer:=TRUE;EnsureBuffer:=TRUE;
