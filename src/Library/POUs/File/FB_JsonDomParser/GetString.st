// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_JsonDomParser/GetString
// === DECLARATION ===
METHOD GetString:STRING(255)
VAR_INPUT value:SJsonValue;END_VAR
VAR id,j,n:UDINT;p:POINTER TO BYTE;END_VAR
// === IMPLEMENTATION ===
GetString:='';id:=ValidateHandle(value);IF id=0 THEN RETURN;END_IF
IF _nodes[id].kind<>3 THEN lastAccessError:=UDINT_TO_DINT(UDINT#16#8004100B);RETURN;END_IF
n:=_nodes[id].valueLen;IF n>255 THEN lastAccessError:=UDINT_TO_DINT(UDINT#16#8004100C);RETURN;END_IF
j:=0;WHILE j<n DO IF _text[_nodes[id].valueAt+j]=0 THEN lastAccessError:=UDINT_TO_DINT(UDINT#16#8004100D);RETURN;END_IF j:=j+1;END_WHILE
p:=ADR(GetString);j:=0;WHILE j<n DO p[j]:=_text[_nodes[id].valueAt+j];j:=j+1;END_WHILE p[n]:=0;
