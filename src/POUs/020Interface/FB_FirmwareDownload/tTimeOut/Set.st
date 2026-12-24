// PATH: _root/Device/Plc Logic/Application/POUs/020Interface/FB_FirmwareDownload/tTimeOut/Set
// === DECLARATION ===
VAR
END_VAR

// === IMPLEMENTATION ===
IF tTimeOut=0 THEN
	itTimeOut := 200000;//200s
ELSE
	itTimeOut := tTimeOut;
END_IF

