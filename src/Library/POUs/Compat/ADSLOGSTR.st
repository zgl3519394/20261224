// PATH: _root/Device/Plc Logic/Application/Library/POUs/Compat/ADSLOGSTR
// === DECLARATION ===
FUNCTION ADSLOGSTR:DINT
VAR_INPUT msgCtrlMask:DWORD;msgFmtStr:STRING(1024);strArg:STRING(255);END_VAR
VAR text:STRING(1280);chunk:STRING(255);pos,i,j,k,outIndex:INT;classId:DINT;result:UDINT;
pText,pChunk,pFormat,pArg:POINTER TO BYTE;END_VAR
// === IMPLEMENTATION ===
// 显式字节拷贝避免STRING(255)函数截断长消息；替换首个%s后分段日志。
pText:=ADR(text);pChunk:=ADR(chunk);pFormat:=ADR(msgFmtStr);pArg:=ADR(strArg);
i:=0;outIndex:=0;
WHILE (i<1024) AND_THEN (pFormat[i]<>0) DO
IF (pFormat[i]=37) AND (pFormat[i+1]=115) THEN
j:=0;WHILE (j<255) AND_THEN (pArg[j]<>0) DO pText[outIndex]:=pArg[j];outIndex:=outIndex+1;j:=j+1;END_WHILE
i:=i+2;
WHILE (i<1024) AND_THEN (pFormat[i]<>0) DO pText[outIndex]:=pFormat[i];outIndex:=outIndex+1;i:=i+1;END_WHILE
ELSE pText[outIndex]:=pFormat[i];outIndex:=outIndex+1;i:=i+1;END_IF
END_WHILE
pText[outIndex]:=0;
classId:=1;IF (msgCtrlMask AND DWORD#2)<>0 THEN classId:=2;END_IF
IF (msgCtrlMask AND DWORD#4)<>0 THEN classId:=4;END_IF
ADSLOGSTR:=0;pos:=0;
WHILE pos<outIndex DO
k:=0;WHILE (k<255) AND (pos+k<outIndex) DO pChunk[k]:=pText[pos+k];k:=k+1;END_WHILE
pChunk[k]:=0;
result:=CmpLog.LogAdd(CmpLog.LogConstants.LOG_STD_LOGGER,'FTS_Motion',classId,0,0,chunk);
GVL_Platform24.lastDiagnosticResult:=result;
IF result<>0 THEN ADSLOGSTR:=-1;END_IF
pos:=pos+255;
END_WHILE
