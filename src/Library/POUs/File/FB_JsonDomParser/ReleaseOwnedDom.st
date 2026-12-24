// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_JsonDomParser/ReleaseOwnedDom
// === DECLARATION ===
METHOD PRIVATE ReleaseOwnedDom:BOOL
// === IMPLEMENTATION ===
// 先失效句柄，再释放自己拥有的存储；失败不丢弃仍需释放的地址。
ReleaseOwnedDom:=TRUE;_root:=0;_token:=0;_ready:=FALSE;hasDocument:=FALSE;documentEpoch:=documentEpoch+1;
IF _nodes<>0 THEN
 _freeResult:=SysMem.SysMemFreeData('FTS_JSON',_nodes);
 IF _freeResult=0 THEN _nodes:=0;ownedFrees:=ownedFrees+1;allocatedBytes:=allocatedBytes-(_nodeCapacity+1)*SIZEOF(ST_FTSJsonNode);_nodeCapacity:=0;
 ELSE ReleaseOwnedDom:=FALSE;END_IF
END_IF
IF _text<>0 THEN
 _freeResult:=SysMem.SysMemFreeData('FTS_JSON',_text);
 IF _freeResult=0 THEN _text:=0;ownedFrees:=ownedFrees+1;allocatedBytes:=allocatedBytes-_textCap;_textCap:=0;
 ELSE ReleaseOwnedDom:=FALSE;END_IF
END_IF
_nodeCount:=0;nodeCount:=0;_textUsed:=0;domDeleteCalls:=domDeleteCalls+1;
IF NOT ReleaseOwnedDom THEN _error:=UDINT_TO_DINT(UDINT#16#80041007);lastError:=_error;END_IF
