// PATH: _root/Device/Plc Logic/Application/POUs/020Interface/FileIO
// === DECLARATION ===
PROGRAM FileIO
VAR
	bFirstFlag: BOOL;
	binit_flag : BOOL;
    FB_FileRead:FTS_JosnNode;
END_VAR
VAR
    uiExTraceCycles : UINT;
    xExTrace : BOOL;
END_VAR
// === IMPLEMENTATION ===
IF uiExTraceCycles < 1502 THEN uiExTraceCycles := uiExTraceCycles + 1; END_IF;
xExTrace := (uiExTraceCycles <= 2) OR (uiExTraceCycles = 1500) OR (uiExTraceCycles = 1501);
IF xExTrace THEN F_ExDeviceTrace('FileIO enter'); END_IF;
IF (control.SysControl.Command.track_fresh 
	OR control.SysControl.Command.mover_fresh 
	OR control.SysControl.Command.system_fresh) AND NOT(FB_FileRead.bBusy) THEN
	binit_flag := FALSE;
	bFirstFlag := FALSE;
END_IF 

FB_FileRead(bExecute:= bFirstFlag,aAxis:= control.vxFTSRef,nSysType := config.LineType); 
IF NOT binit_flag THEN
	bFirstFlag := TRUE;
	binit_flag := TRUE;
END_IF




IF xExTrace THEN F_ExDeviceTrace('FileIO end'); END_IF;
