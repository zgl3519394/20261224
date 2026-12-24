// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_JsonDomParser/FindMemberPath
// === DECLARATION ===
METHOD FindMemberPath:SJsonValue
VAR_INPUT value:SJsonValue;path:STRING(255);END_VAR
VAR cur:SJsonValue;p,q:POINTER TO BYTE;part:STRING(255);i,j,n,index,id:UDINT;c:BYTE;bracket,digits:BOOL;END_VAR
// === IMPLEMENTATION ===
FindMemberPath:=0;cur:=value;p:=ADR(path);n:=0;
WHILE (n<255) AND_THEN (p[n]<>0) DO n:=n+1;END_WHILE
i:=0;IF (n>0) AND_THEN (p[0]=47) THEN i:=1;END_IF
WHILE i<n DO
 part:='';q:=ADR(part);j:=0;bracket:=FALSE;
 IF p[i]=91 THEN bracket:=TRUE;i:=i+1;END_IF
 WHILE i<n DO
  c:=p[i];IF (c=46) OR (c=47) OR (c=91) OR (c=93) THEN EXIT;END_IF
  IF j>=255 THEN RETURN;END_IF
  IF (c=126) AND (i+1<n) THEN
   IF p[i+1]=48 THEN c:=126;i:=i+1;ELSIF p[i+1]=49 THEN c:=47;i:=i+1;ELSE RETURN;END_IF
  END_IF
  q[j]:=c;j:=j+1;i:=i+1;
 END_WHILE
 q[j]:=0;IF j=0 THEN RETURN;END_IF
 id:=ValidateHandle(cur);IF id=0 THEN RETURN;END_IF
 IF bracket OR (_nodes[id].kind=2) THEN
  index:=0;digits:=TRUE;
  FOR id:=0 TO j-1 DO
   IF (q[id]<48) OR (q[id]>57) THEN digits:=FALSE;EXIT;END_IF
   IF index>429496729 THEN digits:=FALSE;EXIT;END_IF
   IF (index=429496729) AND (q[id]>53) THEN digits:=FALSE;EXIT;END_IF
   index:=index*10+BYTE_TO_UDINT(q[id])-48;
  END_FOR
  IF NOT digits THEN RETURN;END_IF
  cur:=GetArrayValueByIdx(cur,index);
 ELSE cur:=FindMember(cur,part);END_IF
 IF cur=0 THEN RETURN;END_IF
 IF bracket THEN IF (i>=n) OR_ELSE (p[i]<>93) THEN RETURN;END_IF i:=i+1;END_IF
 IF i<n THEN
  IF (p[i]=46) OR (p[i]=47) THEN i:=i+1;IF i>=n THEN RETURN;END_IF
  ELSIF p[i]<>91 THEN RETURN;END_IF
 END_IF
END_WHILE
IF ValidateHandle(cur)<>0 THEN FindMemberPath:=cur;END_IF
