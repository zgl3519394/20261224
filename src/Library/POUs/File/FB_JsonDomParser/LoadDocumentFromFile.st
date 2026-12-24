// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FB_JsonDomParser/LoadDocumentFromFile
// === DECLARATION ===
METHOD LoadDocumentFromFile:BOOL
VAR_IN_OUT sFile:STRING;bExec:BOOL;END_VAR
VAR_OUTPUT hrErrorCode:HRESULT;END_VAR
// === IMPLEMENTATION ===
LoadDocumentFromFile := FALSE;
IF (_state <> 0) AND (_state <> 100) AND (_state <> 101) AND NOT bExec THEN
    _cancelled := TRUE;
END_IF

// Every active call advances each owned asynchronous FB once per PLC cycle.
// Parameters stay attached to the instance that owns the handle.
_open(
    xExecute := _state = 10,
    sFileName := _path,
    eFileMode := FILE.MODE.MREAD,
    xExclusive := FALSE
);
_read(
    xExecute := (_state = 20) OR (_state = 21),
    hFile := _handle,
    pBuffer := _readAddress,
    szBuffer := _readCapacity,
    udiTimeOut := ioTimeoutUs
);
_close(xExecute := _state = 30, hFile := _handle);

CASE _state OF
0:
    IF bExec THEN
        _ready := FALSE;
        _cancelled := FALSE;
        _error := 0;
        _closeError := 0;
        closeRetryCount := 0;
        closeHandleInvalidated := FALSE;
        closeFaultLatched := FALSE;
        _path := ResolveInputPath(sFile);
        _size := 0;
        documentEpoch := documentEpoch + 1;
        _discarded := ReleaseOwnedDom();
        IF _discarded THEN
            _discarded := EnsureBuffer(1048577);
        END_IF
        IF _discarded THEN
            _state := 5;
        ELSE
            _state := 90;
        END_IF
    END_IF
5:
    // 串行门控排队：避免多实例同周期并发调用 CAA File 产生底层句柄串扰/5103。
    IF _cancelled THEN
        _error := DINT#-2147467260;
        _state := 90;
    ELSIF FTS_TryLock(ADR(GVL_FTSJsonPaths.ioLock)) THEN
        _hasIoLock := TRUE;
        GVL_FTSJsonPaths.ioLockSeq := GVL_FTSJsonPaths.ioLockSeq + 1;
        _state := 10;
    END_IF
10:
    IF _open.xError THEN
        _error := UDINT_TO_DINT(UDINT#16#80040000 OR INT_TO_UDINT(_open.eError));
        IF _hasIoLock THEN
            GVL_FTSJsonPaths.ioLock := FALSE;
            _hasIoLock := FALSE;
        END_IF
        _state := 90;
    ELSIF _open.xDone THEN
        IF _open.hFile = 0 THEN
            _error := UDINT_TO_DINT(UDINT#16#800413EF);
            closeHandleInvalidated := TRUE;
            IF _hasIoLock THEN
                GVL_FTSJsonPaths.ioLock := FALSE;
                _hasIoLock := FALSE;
            END_IF
            _state := 90;
        ELSE
            _handle := _open.hFile;
            ownsFileHandle := TRUE;
            _readAddress := _buffer;
            _readCapacity := 1048576;
            _state := 20;
        END_IF
    END_IF
20:
    IF _read.xError THEN
        _error := UDINT_TO_DINT(UDINT#16#80040000 OR INT_TO_UDINT(_read.eError));
        _state := 30;
    ELSIF _read.xDone THEN
        _received := TO_UDINT(_read.szSize);
        _readClass := FTS_ReadDisposition(_size, _received, 1048576);
        IF _readClass = 3 THEN
            _error := UDINT_TO_DINT(UDINT#16#80040003);
            _state := 30;
        ELSE
            _size := _size + _received;
            IF _cancelled OR (_readClass = 2) THEN
                _state := 30;
            ELSE
                // A complete FALSE cycle releases the previous read job.
                _state := 22;
            END_IF
        END_IF
    END_IF
22:
    IF _size = 1048576 THEN
        _readAddress := ADR(_probe);
        _readCapacity := 1;
        _state := 21;
    ELSE
        _readAddress := ADR(_buffer[_size]);
        _readCapacity := 1048576 - _size;
        _state := 20;
    END_IF
21:
    IF _read.xError THEN
        _error := UDINT_TO_DINT(UDINT#16#80040000 OR INT_TO_UDINT(_read.eError));
        _state := 30;
    ELSIF _read.xDone THEN
        IF _read.szSize <> 0 THEN
            _error := UDINT_TO_DINT(UDINT#16#80040002);
        END_IF
        _state := 30;
    END_IF
30:
    IF _close.xError THEN
        _closeError := UDINT_TO_DINT(UDINT#16#80040000 OR INT_TO_UDINT(_close.eError));
        IF _error = 0 THEN
            _error := _closeError;
        END_IF
        IF _hasIoLock THEN
            GVL_FTSJsonPaths.ioLock := FALSE;
            _hasIoLock := FALSE;
        END_IF
        // 区分底层句柄已失效(HANDLE_INVALID=5103)与仍可重试关闭两类情况：
        // 句柄已失效时禁止盲重试（避免误关已被池复用的其他实例句柄），清除失效句柄并安全收敛。
        IF _close.eError = FILE.ERROR.HANDLE_INVALID THEN
            _handle := 0;
            ownsFileHandle := FALSE;
            closeHandleInvalidated := TRUE;
            _ready := FALSE;
            _state := 90;
        ELSE
            IF closeRetryCount >= maxCloseRetries THEN
                closeFaultLatched := TRUE;
            END_IF
            _state := 100;
        END_IF
    ELSIF _close.xDone THEN
        _handle := 0;
        ownsFileHandle := FALSE;
        IF _hasIoLock THEN
            GVL_FTSJsonPaths.ioLock := FALSE;
            _hasIoLock := FALSE;
        END_IF
        IF _cancelled THEN
            _error := DINT#-2147467260;
        END_IF
        IF (_error = 0) AND NOT FTS_IsValidJsonUtf8(_buffer, _size) THEN
            _error := UDINT_TO_DINT(UDINT#16#80040005);
        END_IF
        IF _error = 0 THEN
            _buffer[_size] := 0;
            _ready := ParseBuffer(_size);
        END_IF
        _state := 90;
    END_IF
90:
    LoadDocumentFromFile := _ready AND (_error = 0);
    bExec := FALSE;
    _state := 0;
100:
    // Close 暂态/持久失败滞留态：不覆盖句柄、不发起新 Open，等待唯一所有者显式重试或隔离处置。
    bExec := FALSE;
101:
    // 显式重试先经过完整 FALSE 周期复位 _close，再重新获取 I/O 门控锁后切回状态 30。
    bExec := FALSE;
    IF NOT _close.xBusy AND NOT _close.xDone AND NOT _close.xError THEN
        IF _hasIoLock OR FTS_TryLock(ADR(GVL_FTSJsonPaths.ioLock)) THEN
            _hasIoLock := TRUE;
            GVL_FTSJsonPaths.ioLockSeq := GVL_FTSJsonPaths.ioLockSeq + 1;
            _state := 30;
        END_IF
    END_IF
END_CASE
hrErrorCode := _error;
bytesRead := _size;
ioState := _state;
hasBuffer := _buffer <> 0;
hasDocument := _root <> 0;
lastError := _error;
