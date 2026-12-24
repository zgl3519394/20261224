// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_FileWrite
// === DECLARATION ===
{attribute 'no_assign'}
FUNCTION_BLOCK FB_FileWrite
VAR_INPUT
sNetId:STRING;hFile:CAA.HANDLE;pWriteBuff:POINTER TO BYTE;cbWriteLen:UDINT;bExecute:BOOL;tTimeout:TIME:=T#2S;END_VAR
VAR_OUTPUT bBusy,bError,bTimeoutPending:BOOL;nErrId:UDINT;cbWrite:UDINT;bCountConfirmed:BOOL;END_VAR
VAR fb:FILE.Write;lastExecute,active:BOOL;deadline:TON;requestTimeout:TIME;requestLen:UDINT;END_VAR
// === IMPLEMENTATION ===
IF bExecute AND NOT lastExecute AND NOT active THEN
bError:=FALSE;nErrId:=0;bTimeoutPending:=FALSE;requestTimeout:=tTimeout;requestLen:=cbWriteLen;cbWrite:=0;bCountConfirmed:=FALSE;
IF TIME_TO_UDINT(requestTimeout)>4294967 THEN bError:=TRUE;nErrId:=16#80040004;
ELSIF (pWriteBuff=0) AND (requestLen<>0) THEN bError:=TRUE;nErrId:=16#80040006;
ELSIF sNetId<>'' THEN bError:=TRUE;nErrId:=16#80040001;
ELSE
fb(xExecute:=FALSE);fb(xExecute:=TRUE,hFile:=hFile,pBuffer:=pWriteBuff,szSize:=requestLen,udiTimeOut:=TIME_TO_UDINT(requestTimeout)*1000);active:=TRUE;bBusy:=TRUE;
END_IF
ELSIF active THEN
fb(xExecute:=TRUE);
IF fb.xError OR fb.xDone THEN
active:=FALSE;bBusy:=FALSE;bError:=fb.xError;nErrId:=INT_TO_UDINT(fb.eError);
cbWrite:=FTS_FileWriteCompletedCount(fb.xDone,fb.xError,requestLen);bCountConfirmed:=fb.xDone AND NOT fb.xError;
END_IF
END_IF
deadline(IN:=active,PT:=requestTimeout);IF deadline.Q THEN bTimeoutPending:=TRUE;END_IF
lastExecute:=bExecute;
