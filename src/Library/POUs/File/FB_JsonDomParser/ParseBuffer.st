// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_JsonDomParser/ParseBuffer
// === DECLARATION ===
METHOD PRIVATE ParseBuffer:BOOL
VAR_INPUT length:UDINT;END_VAR
VAR pos,start,numberStart,rootIndex,id,parent,textAt,textLen,memBytes,budget:UDINT;depth:UINT;c:BYTE;kind:UINT;valid,container,closed:BOOL;END_VAR
// === IMPLEMENTATION ===
ParseBuffer:=FALSE;budget:=maxHeapBytes;IF budget>4194304 THEN budget:=4194304;END_IF
_error:=0;rootIndex:=0;pos:=0;depth:=0;_textUsed:=0;_nodeCount:=0;
IF NOT FTS_IsValidJsonUtf8(_buffer,length) THEN _error:=UDINT_TO_DINT(UDINT#16#80041005);RETURN;END_IF
// 不分配与输入无关的大型静态DOM；节点数和深度为显式资源限制。
_nodeCapacity:=length/2+1;IF _nodeCapacity>32768 THEN _nodeCapacity:=32768;END_IF
_textCap:=length+1;
memBytes:=(_nodeCapacity+1)*SIZEOF(ST_FTSJsonNode);
IF (allocatedBytes>budget) OR_ELSE (memBytes>budget-allocatedBytes) THEN _error:=DINT#-2147024882;RETURN;END_IF
_nodes:=SysMem.SysMemAllocData('FTS_JSON',memBytes,ADR(_allocResult));
IF _nodes=0 THEN _nodeCapacity:=0;_error:=DINT#-2147024882;RETURN;END_IF
ownedAllocations:=ownedAllocations+1;allocatedBytes:=allocatedBytes+memBytes;
IF (allocatedBytes>budget) OR_ELSE (_textCap>budget-allocatedBytes) THEN _error:=DINT#-2147024882;_discarded:=ReleaseOwnedDom();RETURN;END_IF
_text:=SysMem.SysMemAllocData('FTS_JSON',_textCap,ADR(_allocResult));
IF _text=0 THEN _textCap:=0;_error:=DINT#-2147024882;_discarded:=ReleaseOwnedDom();RETURN;END_IF
ownedAllocations:=ownedAllocations+1;allocatedBytes:=allocatedBytes+_textCap;
IF length>=3 THEN IF (_buffer[0]=16#EF) AND (_buffer[1]=16#BB) AND (_buffer[2]=16#BF) THEN pos:=3;END_IF END_IF
WHILE TRUE DO
 WHILE pos<length DO c:=_buffer[pos];IF (c=32) OR (c=9) OR (c=10) OR (c=13) THEN pos:=pos+1;ELSE EXIT;END_IF END_WHILE
 IF (rootIndex<>0) AND (depth=0) THEN
  IF pos=length THEN EXIT;ELSE _error:=UDINT_TO_DINT(UDINT#16#80041001);EXIT;END_IF
 END_IF
 IF pos>=length THEN _error:=UDINT_TO_DINT(UDINT#16#80041001);EXIT;END_IF
 c:=_buffer[pos];
 IF depth>0 THEN
  parent:=_frames[depth].node;
  IF _nodes[parent].kind=1 THEN
   CASE _frames[depth].phase OF
   0,4:
    IF (c=125) AND (_frames[depth].phase=0) THEN pos:=pos+1;depth:=depth-1;CONTINUE;END_IF
    valid:=ReadString(pos:=pos,textLimit:=length,textAt=>textAt,length=>textLen);
    IF NOT valid THEN _error:=UDINT_TO_DINT(UDINT#16#80041001);EXIT;END_IF
    _frames[depth].nameAt:=textAt;_frames[depth].nameLen:=textLen;_frames[depth].phase:=1;CONTINUE;
   1:
    IF c<>58 THEN _error:=UDINT_TO_DINT(UDINT#16#80041001);EXIT;END_IF
    pos:=pos+1;_frames[depth].phase:=2;CONTINUE;
   3:
    IF c=44 THEN pos:=pos+1;_frames[depth].phase:=4;CONTINUE;
    ELSIF c=125 THEN pos:=pos+1;depth:=depth-1;CONTINUE;
    ELSE _error:=UDINT_TO_DINT(UDINT#16#80041001);EXIT;END_IF
   END_CASE
  ELSE
   IF (_frames[depth].phase=0) AND (c=93) THEN pos:=pos+1;depth:=depth-1;CONTINUE;END_IF
   IF _frames[depth].phase=3 THEN
    IF c=44 THEN pos:=pos+1;_frames[depth].phase:=2;CONTINUE;
    ELSIF c=93 THEN pos:=pos+1;depth:=depth-1;CONTINUE;
    ELSE _error:=UDINT_TO_DINT(UDINT#16#80041001);EXIT;END_IF
   END_IF
  END_IF
 END_IF
 IF _nodeCount>=_nodeCapacity THEN _error:=UDINT_TO_DINT(UDINT#16#80041003);EXIT;END_IF
 _nodeCount:=_nodeCount+1;id:=_nodeCount;SysMem.SysMemSet(ADR(_nodes[id]),BYTE#0,SIZEOF(ST_FTSJsonNode));container:=FALSE;
 IF c=123 THEN kind:=1;pos:=pos+1;container:=TRUE;
 ELSIF c=91 THEN kind:=2;pos:=pos+1;container:=TRUE;
 ELSIF c=34 THEN
  kind:=3;valid:=ReadString(pos:=pos,textLimit:=length,textAt=>textAt,length=>textLen);
  IF NOT valid THEN _error:=UDINT_TO_DINT(UDINT#16#80041001);EXIT;END_IF
  _nodes[id].valueAt:=textAt;_nodes[id].valueLen:=textLen;
 ELSIF (c=45) OR ((c>=48) AND (c<=57)) THEN
  kind:=4;start:=pos;numberStart:=pos;
  IF c=45 THEN pos:=pos+1;END_IF
  IF pos>=length THEN _error:=UDINT_TO_DINT(UDINT#16#80041001);EXIT;END_IF
  IF _buffer[pos]=48 THEN pos:=pos+1;
  ELSIF (_buffer[pos]>=49) AND (_buffer[pos]<=57) THEN
   REPEAT pos:=pos+1;UNTIL (pos>=length) OR_ELSE (_buffer[pos]<48) OR_ELSE (_buffer[pos]>57) END_REPEAT
  ELSE _error:=UDINT_TO_DINT(UDINT#16#80041001);EXIT;END_IF
  IF (pos<length) AND_THEN (_buffer[pos]=46) THEN
   pos:=pos+1;start:=pos;
   WHILE (pos<length) AND_THEN (_buffer[pos]>=48) AND_THEN (_buffer[pos]<=57) DO pos:=pos+1;END_WHILE
   IF pos=start THEN _error:=UDINT_TO_DINT(UDINT#16#80041001);EXIT;END_IF
  END_IF
  IF (pos<length) AND_THEN ((_buffer[pos]=101) OR (_buffer[pos]=69)) THEN
   pos:=pos+1;IF (pos<length) AND_THEN ((_buffer[pos]=43) OR (_buffer[pos]=45)) THEN pos:=pos+1;END_IF
   start:=pos;WHILE (pos<length) AND_THEN (_buffer[pos]>=48) AND_THEN (_buffer[pos]<=57) DO pos:=pos+1;END_WHILE
   IF pos=start THEN _error:=UDINT_TO_DINT(UDINT#16#80041001);EXIT;END_IF
  END_IF
 _nodes[id].valueAt:=numberStart;_nodes[id].valueLen:=pos-numberStart;
 ELSIF (c=116) AND (length-pos>=4) THEN
  IF (_buffer[pos+1]<>114) OR (_buffer[pos+2]<>117) OR (_buffer[pos+3]<>101) THEN _error:=UDINT_TO_DINT(UDINT#16#80041001);EXIT;END_IF
  kind:=5;pos:=pos+4;
 ELSIF (c=102) AND (length-pos>=5) THEN
  IF (_buffer[pos+1]<>97) OR (_buffer[pos+2]<>108) OR (_buffer[pos+3]<>115) OR (_buffer[pos+4]<>101) THEN _error:=UDINT_TO_DINT(UDINT#16#80041001);EXIT;END_IF
  kind:=6;pos:=pos+5;
 ELSIF (c=110) AND (length-pos>=4) THEN
  IF (_buffer[pos+1]<>117) OR (_buffer[pos+2]<>108) OR (_buffer[pos+3]<>108) THEN _error:=UDINT_TO_DINT(UDINT#16#80041001);EXIT;END_IF
  kind:=7;pos:=pos+4;
 ELSE _error:=UDINT_TO_DINT(UDINT#16#80041001);EXIT;END_IF
 _nodes[id].kind:=kind;
 IF depth=0 THEN rootIndex:=id;
 ELSE
  parent:=_frames[depth].node;
  IF _nodes[parent].kind=1 THEN _nodes[id].nameAt:=_frames[depth].nameAt;_nodes[id].nameLen:=_frames[depth].nameLen;END_IF
  IF _frames[depth].last=0 THEN _nodes[parent].first:=id;ELSE _nodes[_frames[depth].last].next:=id;END_IF
  _frames[depth].last:=id;_frames[depth].phase:=3;
 END_IF
 IF container THEN
  IF depth>=64 THEN _error:=UDINT_TO_DINT(UDINT#16#80041004);EXIT;END_IF
  depth:=depth+1;_frames[depth].node:=id;_frames[depth].last:=0;_frames[depth].phase:=0;
 END_IF
END_WHILE
IF _error<>0 THEN _discarded:=ReleaseOwnedDom();RETURN;END_IF
IF NOT FTS_TryLock(ADR(GVL_FTSJsonToken.lock)) THEN _error:=UDINT_TO_DINT(UDINT#16#80041008);_discarded:=ReleaseOwnedDom();RETURN;END_IF
IF GVL_FTSJsonToken.lastToken=UDINT#16#FFFFFFFF THEN
 GVL_FTSJsonToken.lock:=FALSE;_error:=UDINT_TO_DINT(UDINT#16#80041009);_discarded:=ReleaseOwnedDom();RETURN;
END_IF
GVL_FTSJsonToken.lastToken:=GVL_FTSJsonToken.lastToken+1;_token:=GVL_FTSJsonToken.lastToken;GVL_FTSJsonToken.lock:=FALSE;
_root:=SHL(UDINT_TO_ULINT(_token),32) OR UDINT_TO_ULINT(rootIndex);
_ready:=TRUE;hasDocument:=TRUE;nodeCount:=_nodeCount;ParseBuffer:=TRUE;
