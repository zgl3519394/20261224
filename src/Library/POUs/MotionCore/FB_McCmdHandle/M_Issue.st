// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_McCmdHandle/M_Issue
// === DECLARATION ===
METHOD M_Issue : BOOL
VAR_IN_OUT
	stAxis: ST_Axis;
END_VAR
VAR_INPUT
	stData: ST_McCmdData;
END_VAR
VAR
	_nNew: UDINT;
END_VAR

// === IMPLEMENTATION ===
M_Issue := FALSE;
bActive := FALSE;
bDone := FALSE;
bAborted := FALSE;
bError := FALSE;
nErrorId := 0;
bInVelocity := FALSE;
_nId := DWORD_TO_UINT(stAxis.stNcTOPLC.nAxisId);
IF _nId < 1 OR _nId > GVL_MC.MAX_MOVER THEN
	bError := TRUE;
	nErrorId := GVL_Motion.cErrAxisId;
	bIssued := FALSE;
	RETURN;
END_IF
IF NOT M_CoreAlive() THEN
	bError := TRUE;
	nErrorId := GVL_Motion.cErrCoreNotRunning;
	bIssued := FALSE;
	RETURN;
END_IF
_nNew := GVL_Motion.aExt[_nId].stCmd.nSeqEnd + 1;
IF _nNew = 0 THEN
	_nNew := 1;
END_IF
// 序列锁写入顺序：Begin -> Data -> End
GVL_Motion.aExt[_nId].stCmd.nSeqBegin := _nNew;
GVL_Motion.aExt[_nId].stCmd.stData := stData;
GVL_Motion.aExt[_nId].stCmd.nSeqEnd := _nNew;
nSeq := _nNew;
bIssued := TRUE;
_nWaitLatch := 0;
M_Issue := TRUE;
