// PATH: _root/Device/Plc Logic/Application/Library/POUs/File/FTS_MotionDebug
// === DECLARATION ===
FUNCTION_BLOCK FTS_MotionDebug
VAR_INPUT
	nDebugMode: WORD;
	nMaxDecRatio  :UINT;
	nFollowError  :UDINT;
	nMecReserveDis   :UDINT;
END_VAR

// === IMPLEMENTATION ===
// 轴日志打印
GVL_MC.cDebug:=nDebugMode.0;
GVL_MC.bDebugDecAcc:=nDebugMode.1;
GVL_MC.bEmStop:=nDebugMode.2;
GVL_MC.bEmStopVMode:=nDebugMode.3;
// 07.13
IF nMaxDecRatio<>0 THEN 
	GVL_MC.nMaxDecRatio:=ABS(nMaxDecRatio);
END_IF
IF nFollowError<>0 THEN 
	GVL_MC.nFollowError:=ABS(nFollowError);
END_IF

IF nMecReserveDis<>0 THEN 
	GVL_MC.nMecReserveDis:=ABS(nMecReserveDis);
END_IF

