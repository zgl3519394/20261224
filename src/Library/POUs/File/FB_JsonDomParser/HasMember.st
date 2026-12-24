// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_JsonDomParser/HasMember
// === DECLARATION ===
METHOD HasMember:BOOL
VAR_INPUT value:SJsonValue;key:STRING(255);END_VAR
// === IMPLEMENTATION ===
HasMember:=FindMember(value,key)<>0;
