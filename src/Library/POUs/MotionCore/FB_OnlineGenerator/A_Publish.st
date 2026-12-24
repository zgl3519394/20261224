// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_OnlineGenerator/A_Publish
// === IMPLEMENTATION ===
// 发布给交通管理器（下一周期使用）
stExt.stShared.bV2 := TRUE;
stExt.stShared.nGenCycle := GVL_Motion.nCoreCycle;
stExt.stShared.bEnabled := stAxis.stAxisStatus.bEnabled AND _bInit;
stExt.stShared.nRawRoad := _nRawRoad;
stExt.stShared.fRawPos := _fRawPos;
stExt.stShared.fRawVel := _fRawSign * _fV;
stExt.stShared.fRawAcc := _fRawSign * _fA;
IF _bSAct THEN
	stExt.stShared.fJerk := _fJerk;
ELSE
	stExt.stShared.fJerk := 0;
END_IF
stExt.stShared.nOutRoad := _nOutRoad;
stExt.stShared.fOutPos := _fOutPos;
stExt.stShared.fOutVel := _fOutSign * _fOutV;
IF _fDec > 0 THEN
	stExt.stShared.fDec := _fDec;
ELSE
	stExt.stShared.fDec := stAxis.stAxisParam.stDynamicDefault.fDefaultDeceleration;
END_IF
stExt.stShared.fDecEmg := stExt.stShared.fDec * _fDecEmgRatio;
IF _fGap > 0 THEN
	stExt.stShared.fGap := _fGap;
ELSE
	stExt.stShared.fGap := ABS(stAxis.stAxisParam.fGap);
END_IF
stExt.stShared.bNoCollision := _bCmdActive AND _stCmd.bNoCollision;
stExt.stShared.stFrame := _stFrame;
IF _bCmdActive AND _stCmd.stLink.bActive THEN
	stExt.stShared.stLink := _stCmd.stLink;
ELSE
	stExt.stShared.stLink.bActive := FALSE;
END_IF
stExt.stShared.nHistIdx := (stExt.stShared.nHistIdx + 1) MOD GVL_Motion.cMaxLag;
stExt.stShared.aHistRoad[stExt.stShared.nHistIdx] := _nOutRoad;
stExt.stShared.aHistPos[stExt.stShared.nHistIdx] := _fOutPos;
