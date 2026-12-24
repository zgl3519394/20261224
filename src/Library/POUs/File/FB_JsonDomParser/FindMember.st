// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_JsonDomParser/FindMember
// === DECLARATION ===
METHOD FindMember:SJsonValue
VAR_INPUT value:SJsonValue;key:STRING(255);END_VAR
VAR id,child,n,j:UDINT;p:POINTER TO BYTE;match:BOOL;END_VAR
// === IMPLEMENTATION ===
FindMember:=0;id:=ValidateHandle(value);IF id=0 THEN RETURN;END_IF
IF _nodes[id].kind<>1 THEN lastAccessError:=UDINT_TO_DINT(UDINT#16#8004100B);RETURN;END_IF
p:=ADR(key);n:=0;WHILE (n<255) AND_THEN (p[n]<>0) DO n:=n+1;END_WHILE
child:=_nodes[id].first;
WHILE child<>0 DO
 match:=_nodes[child].nameLen=n;
 IF match THEN
  j:=0;WHILE j<n DO IF _text[_nodes[child].nameAt+j]<>p[j] THEN match:=FALSE;EXIT;END_IF j:=j+1;END_WHILE
 END_IF
 IF match THEN FindMember:=SHL(UDINT_TO_ULINT(_token),32) OR UDINT_TO_ULINT(child);RETURN;END_IF
 child:=_nodes[child].next;
END_WHILE
