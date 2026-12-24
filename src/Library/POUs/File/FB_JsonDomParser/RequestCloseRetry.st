// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_JsonDomParser/RequestCloseRetry
// === DECLARATION ===
METHOD RequestCloseRetry:BOOL
// === IMPLEMENTATION ===
// 由唯一所有者明确请求一次有界关闭重试；句柄已失效(5103)或达重试上限时拒绝。
RequestCloseRetry := FALSE;
IF (_state <> 100) OR NOT ownsFileHandle OR (_handle = 0) OR _close.xBusy OR closeHandleInvalidated OR closeFaultLatched THEN
    RETURN;
END_IF
IF closeRetryCount >= maxCloseRetries THEN
    closeFaultLatched := TRUE;
    RETURN;
END_IF
closeRetryCount := closeRetryCount + 1;
_state := 101;
ioState := 101;
RequestCloseRetry := TRUE;
