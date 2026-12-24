// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_FileClose
// === DECLARATION ===
{attribute 'no_assign'}
FUNCTION_BLOCK FB_FileClose
VAR_INPUT
sNetId:STRING;hFile:CAA.HANDLE;bExecute:BOOL;tTimeout:TIME:=T#2S;END_VAR
VAR_OUTPUT bBusy,bError,bTimeoutPending:BOOL;nErrId:UDINT;END_VAR
VAR fb:FILE.Close;lastExecute,active:BOOL;deadline:TON;requestTimeout:TIME;END_VAR
// === IMPLEMENTATION ===
IF bExecute AND NOT lastExecute AND NOT active THEN
bError:=FALSE;nErrId:=0;bTimeoutPending:=FALSE;requestTimeout:=tTimeout;
IF sNetId<>'' THEN bError:=TRUE;nErrId:=16#80040001;
ELSE
fb(xExecute:=FALSE);fb(xExecute:=TRUE,hFile:=hFile);active:=TRUE;bBusy:=TRUE;
END_IF
ELSIF active THEN
fb(xExecute:=TRUE);
IF fb.xError OR fb.xDone THEN
active:=FALSE;bBusy:=FALSE;bError:=fb.xError;nErrId:=INT_TO_UDINT(fb.eError);

END_IF
END_IF
deadline(IN:=active,PT:=requestTimeout);IF deadline.Q THEN bTimeoutPending:=TRUE;END_IF
lastExecute:=bExecute;
