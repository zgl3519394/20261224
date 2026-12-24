// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_JsonDomParser/PrepareShutdown
// === DECLARATION ===
METHOD PrepareShutdown:BOOL
VAR cancelledExecute:BOOL;unusedPath:STRING;ignoredError:HRESULT;ignoredLoaded:BOOL;END_VAR
// === IMPLEMENTATION ===
// 唯一所有者在周期任务中调用直至TRUE，再停止/删除实例。
// 取消后仍推进原异步块，保持缓冲区有效，直到关闭完成。
PrepareShutdown:=FALSE;
IF _state<>0 THEN
 cancelledExecute:=FALSE;
 ignoredLoaded:=LoadDocumentFromFile(sFile:=unusedPath,bExec:=cancelledExecute,hrErrorCode=>ignoredError);
END_IF;
IF (_state<>0) OR ownsFileHandle THEN RETURN;END_IF;
PrepareShutdown:=ReleaseDocument();
