// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_JsonDomParser/GetArrayValueByIdx
// === DECLARATION ===
METHOD GetArrayValueByIdx:SJsonValue
VAR_INPUT value:SJsonValue;index:UDINT;END_VAR
VAR id,child,i:UDINT;END_VAR
// === IMPLEMENTATION ===
GetArrayValueByIdx:=0;id:=ValidateHandle(value);IF id=0 THEN RETURN;END_IF
IF _nodes[id].kind<>2 THEN lastAccessError:=UDINT_TO_DINT(UDINT#16#8004100B);RETURN;END_IF
child:=_nodes[id].first;i:=0;
WHILE child<>0 DO
 IF i=index THEN GetArrayValueByIdx:=SHL(UDINT_TO_ULINT(_token),32) OR UDINT_TO_ULINT(child);RETURN;END_IF
 child:=_nodes[child].next;i:=i+1;
END_WHILE
