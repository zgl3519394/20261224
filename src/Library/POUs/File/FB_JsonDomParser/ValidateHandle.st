// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_JsonDomParser/ValidateHandle
// === DECLARATION ===
METHOD PRIVATE ValidateHandle:UDINT
VAR_INPUT value:SJsonValue;END_VAR
VAR id:UDINT;END_VAR
// === IMPLEMENTATION ===
ValidateHandle:=0;lastAccessError:=0;id:=ULINT_TO_UDINT(value);
IF NOT hasDocument OR (_nodes=0) OR (_token=0) THEN lastAccessError:=UDINT_TO_DINT(UDINT#16#8004100A);RETURN;END_IF
IF (ULINT_TO_UDINT(SHR(value,32))<>_token) OR (id=0) OR (id>_nodeCount) THEN lastAccessError:=UDINT_TO_DINT(UDINT#16#8004100A);RETURN;END_IF
ValidateHandle:=id;
