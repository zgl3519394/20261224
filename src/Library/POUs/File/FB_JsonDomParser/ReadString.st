// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_JsonDomParser/ReadString
// === DECLARATION ===
METHOD PRIVATE ReadString:BOOL
VAR_IN_OUT pos:UDINT;END_VAR
VAR_INPUT textLimit:UDINT;END_VAR
VAR_OUTPUT textAt,length:UDINT;END_VAR
VAR c:BYTE;code,low:UDINT;valid:BOOL;END_VAR
// === IMPLEMENTATION ===
ReadString:=FALSE;textAt:=_textUsed;length:=0;
IF (pos>=textLimit) OR_ELSE (_buffer[pos]<>34) THEN RETURN;END_IF
pos:=pos+1;
WHILE pos<textLimit DO
 c:=_buffer[pos];pos:=pos+1;
 IF c=34 THEN length:=_textUsed-textAt;ReadString:=TRUE;RETURN;END_IF
 IF c<32 THEN RETURN;END_IF
 IF c=92 THEN
  IF pos>=textLimit THEN RETURN;END_IF
  c:=_buffer[pos];pos:=pos+1;
  CASE c OF
   34,47,92:;
   98:c:=8;102:c:=12;110:c:=10;114:c:=13;116:c:=9;
   117:
    valid:=ReadHex4(pos:=pos,textLimit:=textLimit,code=>code);IF NOT valid THEN RETURN;END_IF
    IF (code>=16#D800) AND (code<=16#DBFF) THEN
     IF textLimit-pos<2 THEN RETURN;END_IF
     IF (_buffer[pos]<>92) OR (_buffer[pos+1]<>117) THEN RETURN;END_IF
     pos:=pos+2;valid:=ReadHex4(pos:=pos,textLimit:=textLimit,code=>low);
     IF NOT valid OR (low<16#DC00) OR (low>16#DFFF) THEN RETURN;END_IF
     code:=16#10000+(code-16#D800)*1024+(low-16#DC00);
    ELSIF (code>=16#DC00) AND (code<=16#DFFF) THEN RETURN;END_IF
    // 解码最多4字节；总解码字节不超过输入，因此arena上限为文档长度+1。
    IF _textCap-_textUsed<4 THEN RETURN;END_IF
    IF code<16#80 THEN _text[_textUsed]:=UDINT_TO_BYTE(code);_textUsed:=_textUsed+1;
    ELSIF code<16#800 THEN
     _text[_textUsed]:=UDINT_TO_BYTE(16#C0+SHR(code,6));_text[_textUsed+1]:=UDINT_TO_BYTE(16#80+(code AND 63));_textUsed:=_textUsed+2;
    ELSIF code<16#10000 THEN
     _text[_textUsed]:=UDINT_TO_BYTE(16#E0+SHR(code,12));_text[_textUsed+1]:=UDINT_TO_BYTE(16#80+(SHR(code,6) AND 63));_text[_textUsed+2]:=UDINT_TO_BYTE(16#80+(code AND 63));_textUsed:=_textUsed+3;
    ELSE
     _text[_textUsed]:=UDINT_TO_BYTE(16#F0+SHR(code,18));_text[_textUsed+1]:=UDINT_TO_BYTE(16#80+(SHR(code,12) AND 63));_text[_textUsed+2]:=UDINT_TO_BYTE(16#80+(SHR(code,6) AND 63));_text[_textUsed+3]:=UDINT_TO_BYTE(16#80+(code AND 63));_textUsed:=_textUsed+4;
    END_IF
    CONTINUE;
   ELSE RETURN;
  END_CASE
 END_IF
 IF _textUsed>=_textCap THEN RETURN;END_IF
 _text[_textUsed]:=c;_textUsed:=_textUsed+1;
END_WHILE
