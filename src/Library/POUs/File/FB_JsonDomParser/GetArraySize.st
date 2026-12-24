// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_JsonDomParser/GetArraySize
// === DECLARATION ===
METHOD GetArraySize:UDINT
VAR_INPUT value:SJsonValue;END_VAR
VAR id,child:UDINT;END_VAR
// === IMPLEMENTATION ===
GetArraySize:=0;id:=ValidateHandle(value);IF id=0 THEN RETURN;END_IF
IF _nodes[id].kind<>2 THEN lastAccessError:=UDINT_TO_DINT(UDINT#16#8004100B);RETURN;END_IF
child:=_nodes[id].first;WHILE child<>0 DO GetArraySize:=GetArraySize+1;child:=_nodes[child].next;END_WHILE
