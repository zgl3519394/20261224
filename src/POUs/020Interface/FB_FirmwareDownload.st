// PATH: _root/Device/Plc Logic/Application/POUs/020Interface/FB_FirmwareDownload
// === DECLARATION ===
FUNCTION_BLOCK FB_FirmwareDownload IMPLEMENTS iFirmwareDownload
VAR_INPUT
    xMaintenanceEnabled : BOOL;
    usiMaster : USINT := 1;
    sRemoteFilename : STRING(80);
END_VAR
VAR CONSTANT
    MAX_SLAVE : UINT := 200;
END_VAR
VAR
    itExecute, itReset, bWrite : BOOL;
    itPassword : DWORD;
    itFilsPath : STRING(255);
    itTimeOut : UDINT := 200000;
    itSdoData : UINT;
    itSdoData1 : UDINT;
    itProgress, itErrorID : UDINT;
    itBusy, itError : BOOL;
    itDoneCount, DownLoadStep : UINT;
    uUpDataLaneCount, uiSlot, uiLane, uiAddress, x : UINT;
    uSlaveAddress : ARRAY[0..199] OF UINT;
    aStationError : ARRAY[0..199] OF UDINT;
    landIDErrorFlag : BOOL;
    xSdoOnly, xBootRequested : BOOL;
    usiActiveMaster : USINT;
    sActiveRemoteFilename : STRING(80);
    dwActivePassword : DWORD;
    udiSdoValue : UDINT;
    uiSdoBytes : UINT;
    tTransferTimeout : TIME;
    pMaster : POINTER TO IoDrvEthercatDriverLib.IoDrvEtherCAT;
    pSlave : POINTER TO IoDrvEthercatDriverLib.ETCSlave;
    wPreviousState : WORD;
    sActiveFilePath : STRING(255);
    fbFoe : ETCStack.ETC_FoE_Download;
    fbSdo : ETCStack.ETC_CO_SdoWrite;
    fbExecuteEdge, fbWriteEdge : R_TRIG;
    fbBootTimer, fbTransferTimer, fbRestoreTimer : TON;
    hFirmware : POINTER TO BYTE;
    fileResult : UDINT;
    xwFileSize, xwBytesRead, xwChunk, xwRead : __XWORD;
    abyFirmware : ARRAY[0..1048575] OF BYTE;
    udiStationError : UDINT;
END_VAR
// === IMPLEMENTATION ===
fbExecuteEdge(CLK := itExecute);
fbWriteEdge(CLK := bWrite);
fbBootTimer(IN := DownLoadStep = 35, PT := T#30s);
fbTransferTimer(IN := DownLoadStep = 40, PT := tTransferTimeout);
fbRestoreTimer(IN := DownLoadStep = 55, PT := T#30s);

fbFoe(xExecute := DownLoadStep = 40,
    usiCom := usiActiveMaster, uiDevice := uiAddress,
    pbyData := ADR(abyFirmware[0]), udiDataSize := __XWORD_TO_UDINT(xwFileSize),
    dwPassword := dwActivePassword, strFilename := sActiveRemoteFilename);
fbSdo(xExecute := DownLoadStep = 30, usiCom := usiActiveMaster, uiDevice := uiAddress,
    wIndex := 16#5FFF, bySubindex := 0, udiTimeOut := 1000,
    pBuffer := ADR(udiSdoValue), szSize := uiSdoBytes);

CASE DownLoadStep OF
    0:
        IF fbExecuteEdge.Q OR fbWriteEdge.Q THEN
            itDoneCount := 0;
            itProgress := 0;
            itErrorID := 0;
            itError := FALSE;
            uiSlot := 0;
            FOR x := 0 TO MAX_SLAVE - 1 DO
                aStationError[x] := 0;
            END_FOR;
            xSdoOnly := fbWriteEdge.Q AND NOT fbExecuteEdge.Q;
            IF NOT xMaintenanceEnabled OR landIDErrorFlag OR uUpDataLaneCount = 0
                OR usiMaster = 0 OR (NOT xSdoOnly AND (itFilsPath = '' OR sRemoteFilename = '')) THEN
                itErrorID := 16#7001;
                itError := TRUE;
                DownLoadStep := 99;
            ELSE
                itBusy := TRUE;
                usiActiveMaster := usiMaster;
                sActiveRemoteFilename := sRemoteFilename;
                sActiveFilePath := itFilsPath;
                dwActivePassword := itPassword;
                tTransferTimeout := UDINT_TO_TIME(itTimeOut);
                IF itSdoData1 <> 0 THEN
                    udiSdoValue := itSdoData1;
                    uiSdoBytes := 4;
                ELSE
                    udiSdoValue := itSdoData;
                    uiSdoBytes := 2;
                END_IF;
                IF xSdoOnly THEN
                    DownLoadStep := 20;
                ELSE
                    DownLoadStep := 10;
                END_IF;
            END_IF;
        END_IF;

    10:
        xwFileSize := SysFile.SysFileGetSize(szFileName := sActiveFilePath, pResult := ADR(fileResult));
        IF fileResult <> 0 OR xwFileSize = 0 OR xwFileSize > SIZEOF(abyFirmware) THEN
            itErrorID := 16#7002;
            DownLoadStep := 90;
        ELSE
            hFirmware := SysFile.SysFileOpen(szFile := sActiveFilePath, am := SysFile.ACCESS_MODE.AM_READ,
                pResult := ADR(fileResult));
            IF fileResult <> 0 THEN
                itErrorID := 16#7002;
                DownLoadStep := 90;
            ELSE
                xwBytesRead := 0;
                DownLoadStep := 11;
            END_IF;
        END_IF;

    11:
        xwChunk := MIN(xwFileSize - xwBytesRead, 4096);
        xwRead := SysFile.SysFileRead(hFile := hFirmware, pbyBuffer := ADR(abyFirmware[xwBytesRead]),
            ulSize := xwChunk, pResult := ADR(fileResult));
        IF fileResult <> 0 OR xwRead = 0 THEN
            itErrorID := 16#7002;
            DownLoadStep := 12;
        ELSE
            xwBytesRead := xwBytesRead + xwRead;
            IF xwBytesRead = xwFileSize THEN DownLoadStep := 12; END_IF;
        END_IF;

    12:
        fileResult := SysFile.SysFileClose(hFile := hFirmware);
        IF fileResult <> 0 THEN itErrorID := 16#7002; END_IF;
        IF itErrorID = 0 THEN DownLoadStep := 20; ELSE DownLoadStep := 90; END_IF;

    20:
        udiStationError := 0;
        xBootRequested := FALSE;
        uiLane := uSlaveAddress[uiSlot];
        uiAddress := SdoRW.aMotorSdoSlaveAddress[uiLane];
        IF uiAddress = 0 THEN uiAddress := 1000 + uiLane; END_IF;
        pMaster := IoDrvEthercatDriverLib.g_pFirstMaster;
        WHILE pMaster <> 0 DO
            IF pMaster^.InstanceNumber = usiActiveMaster THEN EXIT; END_IF;
            pMaster := pMaster^.NextInstance;
        END_WHILE;
        pSlave := 0;
        IF pMaster <> 0 THEN
            IF pMaster^.xConfigFinished THEN pSlave := pMaster^.FirstSlave; END_IF;
        END_IF;
        WHILE pSlave <> 0 DO
            IF pSlave^.SlaveAddr = uiAddress THEN EXIT; END_IF;
            pSlave := pSlave^.NextInstance;
        END_WHILE;
        IF NOT xMaintenanceEnabled OR pSlave = 0 THEN
            udiStationError := 16#7003;
            DownLoadStep := 60;
        ELSIF xSdoOnly THEN
            DownLoadStep := 30;
        ELSE
            wPreviousState := TO_WORD(pSlave^.wState);
            IF wPreviousState = TO_WORD(ETCStack.ETC_SLAVE_STATE.ETC_SLAVE_BOOT) THEN
                wPreviousState := TO_WORD(ETCStack.ETC_SLAVE_STATE.ETC_SLAVE_PREOPERATIONAL);
                xBootRequested := TRUE;
                DownLoadStep := 40;
            ELSIF pSlave^.SetOpMode(wOpMode := ETCStack.ETC_SLAVE_STATE.ETC_SLAVE_BOOT) THEN
                xBootRequested := TRUE;
                DownLoadStep := 35;
            ELSE
                udiStationError := 16#7004;
                DownLoadStep := 60;
            END_IF;
        END_IF;

    30:
        IF fbSdo.xDone THEN
            DownLoadStep := 60;
        ELSIF fbSdo.xError THEN
            udiStationError := fbSdo.udiSdoAbort;
            IF udiStationError = 0 THEN udiStationError := 16#7005; END_IF;
            DownLoadStep := 60;
        END_IF;

    35:
        IF TO_WORD(pSlave^.wState) = TO_WORD(ETCStack.ETC_SLAVE_STATE.ETC_SLAVE_BOOT) THEN
            DownLoadStep := 40;
        ELSIF fbBootTimer.Q THEN
            udiStationError := 16#7004;
            DownLoadStep := 50;
        END_IF;

    40:
        IF fbTransferTimer.Q THEN udiStationError := 16#7006; END_IF;
        IF fbFoe.xError THEN
            udiStationError := TO_UDINT(fbFoe.Errorcode);
            IF udiStationError = 0 THEN udiStationError := 16#7006; END_IF;
        END_IF;
        IF fbFoe.xDone OR fbFoe.xError THEN DownLoadStep := 50; END_IF;

    50:
        IF xBootRequested AND TO_WORD(pSlave^.wState) <> wPreviousState THEN
            pSlave^.SetOpMode(wOpMode := wPreviousState);
            DownLoadStep := 55;
        ELSE
            DownLoadStep := 60;
        END_IF;

    55:
        IF TO_WORD(pSlave^.wState) = wPreviousState THEN
            DownLoadStep := 60;
        ELSIF fbRestoreTimer.Q THEN
            udiStationError := 16#7007;
            DownLoadStep := 60;
        END_IF;

    60:
        aStationError[uiSlot] := udiStationError;
        IF udiStationError = 0 THEN
            itDoneCount := itDoneCount + 1;
        ELSIF itErrorID = 0 THEN
            itErrorID := udiStationError;
        END_IF;
        uiSlot := uiSlot + 1;
        itProgress := UINT_TO_UDINT(uiSlot) * 100 / UINT_TO_UDINT(uUpDataLaneCount);
        IF uiSlot >= uUpDataLaneCount THEN
            DownLoadStep := 90;
        ELSE
            DownLoadStep := 20;
        END_IF;

    90:
        itBusy := FALSE;
        itError := itErrorID <> 0;
        IF itError THEN DownLoadStep := 99; ELSE DownLoadStep := 0; END_IF;

    99:
        IF itReset THEN
            itError := FALSE;
            itErrorID := 0;
            DownLoadStep := 0;
        END_IF;
END_CASE;
