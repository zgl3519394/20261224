// PATH: _root/Device/Plc Logic/Application/POUs/020Interface/FB_FirmwareDownload/updateLaneID
// === DECLARATION ===
METHOD updateLaneID : BOOL
VAR_INPUT
	laneID: ARRAY[0..199] OF UINT;
END_VAR

// === IMPLEMENTATION ===
updateLaneID := FALSE;
IF DownLoadStep <> 0 THEN RETURN; END_IF;
uUpDataLaneCount := 0;
landIDErrorFlag := FALSE;
FOR x := 0 TO MAX_SLAVE - 1 DO
    IF laneID[x] = 0 THEN EXIT; END_IF;
    IF laneID[x] > 1000 THEN
        landIDErrorFlag := TRUE;
        RETURN;
    END_IF;
    uSlaveAddress[x] := laneID[x];
    uUpDataLaneCount := uUpDataLaneCount + 1;
END_FOR;
landIDErrorFlag := uUpDataLaneCount = 0;
updateLaneID := NOT landIDErrorFlag;
