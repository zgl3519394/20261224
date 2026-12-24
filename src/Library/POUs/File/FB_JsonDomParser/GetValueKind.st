// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_JsonDomParser/GetValueKind
// === DECLARATION ===
METHOD GetValueKind:UINT
VAR_INPUT value:SJsonValue;END_VAR
VAR id:UDINT;END_VAR
// === IMPLEMENTATION ===
GetValueKind:=0;id:=ValidateHandle(value);IF id<>0 THEN GetValueKind:=_nodes[id].kind;END_IF
