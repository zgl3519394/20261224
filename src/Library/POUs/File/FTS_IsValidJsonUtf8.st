// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FTS_IsValidJsonUtf8
// === DECLARATION ===
FUNCTION FTS_IsValidJsonUtf8:BOOL
VAR_INPUT p:POINTER TO BYTE;n:UDINT;END_VAR
VAR i,j,need:UDINT;c,lo,hi:BYTE;END_VAR
// === IMPLEMENTATION ===
FTS_IsValidJsonUtf8:=FALSE;
IF (p=0) AND (n<>0) THEN RETURN;END_IF
i:=0;

WHILE i<n DO
	c:=p[i];need:=0;lo:=16#80;hi:=16#BF;
	IF c=0 THEN RETURN;
	ELSIF c<16#80 THEN i:=i+1;CONTINUE;
	ELSIF (c>=16#C2) AND (c<=16#DF) THEN need:=1;
	ELSIF (c>=16#E0) AND (c<=16#EF) THEN need:=2;IF c=16#E0 THEN lo:=16#A0;ELSIF c=16#ED THEN hi:=16#9F;END_IF
	ELSIF (c>=16#F0) AND (c<=16#F4) THEN need:=3;IF c=16#F0 THEN lo:=16#90;ELSIF c=16#F4 THEN hi:=16#8F;END_IF
	ELSE RETURN;END_IF
	IF n-i<=need THEN RETURN;END_IF
	IF (p[i+1]<lo) OR (p[i+1]>hi) THEN RETURN;END_IF
	FOR j:=2 TO need DO IF (p[i+j]<16#80) OR (p[i+j]>16#BF) THEN RETURN;END_IF END_FOR
	i:=i+need+1;
END_WHILE
FTS_IsValidJsonUtf8:=TRUE;
