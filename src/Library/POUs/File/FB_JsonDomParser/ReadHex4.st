// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_JsonDomParser/ReadHex4
// === DECLARATION ===
METHOD PRIVATE ReadHex4:BOOL
VAR_IN_OUT pos:UDINT;END_VAR
VAR_INPUT textLimit:UDINT;END_VAR
VAR_OUTPUT code:UDINT;END_VAR
VAR j:UINT;c:BYTE;v:UDINT;END_VAR
// === IMPLEMENTATION ===
ReadHex4:=FALSE;code:=0;
IF (pos>textLimit) OR (textLimit-pos<4) THEN RETURN;END_IF
FOR j:=1 TO 4 DO
 c:=_buffer[pos];pos:=pos+1;
 IF (c>=48) AND (c<=57) THEN v:=BYTE_TO_UDINT(c)-48;
 ELSIF (c>=65) AND (c<=70) THEN v:=BYTE_TO_UDINT(c)-55;
 ELSIF (c>=97) AND (c<=102) THEN v:=BYTE_TO_UDINT(c)-87;
 ELSE RETURN;END_IF
 code:=code*16+v;
END_FOR
ReadHex4:=TRUE;
