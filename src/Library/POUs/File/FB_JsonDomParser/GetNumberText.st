// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_JsonDomParser/GetNumberText
// === DECLARATION ===
METHOD GetNumberText:STRING(255)
VAR_INPUT value:SJsonValue;END_VAR
VAR id,j,n:UDINT;p:POINTER TO BYTE;END_VAR
// === IMPLEMENTATION ===
GetNumberText:='';id:=ValidateHandle(value);IF id=0 THEN RETURN;END_IF
IF _nodes[id].kind<>4 THEN lastAccessError:=UDINT_TO_DINT(UDINT#16#8004100B);RETURN;END_IF
n:=_nodes[id].valueLen;IF n>255 THEN lastAccessError:=UDINT_TO_DINT(UDINT#16#8004100C);RETURN;END_IF
p:=ADR(GetNumberText);j:=0;WHILE j<n DO p[j]:=_buffer[_nodes[id].valueAt+j];j:=j+1;END_WHILE p[n]:=0;
