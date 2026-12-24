// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_JsonDomParser
// === DECLARATION ===
{attribute 'no_assign'}
FUNCTION_BLOCK FB_JsonDomParser
VAR_INPUT maxHeapBytes:UDINT:=4194304;ioTimeoutUs:UDINT:=2000000;maxCloseRetries:UDINT:=3;END_VAR
VAR_OUTPUT
documentEpoch,bufferAllocations,bufferFrees,domDeleteCalls,bytesRead,ioState:UDINT;
ownedAllocations,ownedFrees,allocatedBytes,nodeCount:UDINT;
hasBuffer,hasDocument,ownsFileHandle:BOOL;lastError,lastAccessError:HRESULT;
closeRetryCount:UDINT;closeHandleInvalidated,closeFaultLatched:BOOL;
END_VAR
VAR
_open:FILE.Open;_read:FILE.Read;_close:FILE.Close;
_buffer,_text:POINTER TO BYTE;_nodes:POINTER TO ST_FTSJsonNode;
_bufferCap,_textCap,_nodeCapacity,_nodeCount,_textUsed,_token:UDINT;
_allocResult,_freeResult,_size,_received:UDINT;_probe:BYTE;_readClass:UINT;
_root:SJsonValue;_state:UINT;_error,_closeError:HRESULT;_path:STRING(255);_handle:CAA.HANDLE;
_ready,_cancelled,_discarded,_hasIoLock:BOOL;
_frames:ARRAY[1..64] OF ST_FTSJsonFrame;
_readAddress:POINTER TO BYTE;_readCapacity:UDINT;
END_VAR
// === IMPLEMENTATION ===

