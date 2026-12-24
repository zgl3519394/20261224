// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_FileOpen
// === DECLARATION ===
{attribute 'no_assign'}
FUNCTION_BLOCK FB_FileOpen
VAR_INPUT
sNetId:STRING;sPathName:STRING(255);nMode:FILE.MODE;ePath:UINT;bExecute:BOOL;tTimeout:TIME:=T#2S;END_VAR
VAR_OUTPUT bBusy,bError,bTimeoutPending:BOOL;nErrId:UDINT;hFile:CAA.HANDLE;END_VAR
VAR fb:FILE.Open;lastExecute,active:BOOL;deadline:TON;requestTimeout:TIME;END_VAR
// === IMPLEMENTATION ===
IF bExecute AND NOT lastExecute AND NOT active THEN
bError:=FALSE;nErrId:=0;bTimeoutPending:=FALSE;requestTimeout:=tTimeout;hFile:=0;
IF sNetId<>'' THEN bError:=TRUE;nErrId:=16#80040001;
ELSE
fb(xExecute:=FALSE);fb(xExecute:=TRUE,sFileName:=sPathName,eFileMode:=nMode,xExclusive:=FALSE);active:=TRUE;bBusy:=TRUE;
END_IF
ELSIF active THEN
fb(xExecute:=TRUE);
IF fb.xError OR fb.xDone THEN
active:=FALSE;bBusy:=FALSE;bError:=fb.xError;nErrId:=INT_TO_UDINT(fb.eError);
IF fb.xDone THEN hFile:=fb.hFile;END_IF
END_IF
END_IF
deadline(IN:=active,PT:=requestTimeout);IF deadline.Q THEN bTimeoutPending:=TRUE;END_IF
lastExecute:=bExecute;
