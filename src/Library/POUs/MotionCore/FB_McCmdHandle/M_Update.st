// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_McCmdHandle/M_Update
// === DECLARATION ===
// 每个慢周期调用一次（仅在已下发时有效）
METHOD M_Update : BOOL
VAR
	_refSt: REFERENCE TO ST_McStatus;
	_nLat: UDINT;
END_VAR

// === IMPLEMENTATION ===
M_Update := FALSE;
IF NOT bIssued OR _nId < 1 OR _nId > GVL_MC.MAX_MOVER THEN
	RETURN;
END_IF
_refSt REF= GVL_Motion.aExt[_nId].stStatus;
_nLat := _refSt.nLatchedSeq;
IF _refSt.nErrorSeq = nSeq THEN
	bError := TRUE;
	nErrorId := _refSt.nErrorId;
	bActive := FALSE;
	bIssued := FALSE;
ELSIF _refSt.nDoneSeq = nSeq THEN
	bDone := TRUE;
	bActive := FALSE;
	bIssued := FALSE;
ELSIF _refSt.nAbortSeq = nSeq
      OR GVL_Motion.aExt[_nId].stCmd.nSeqEnd <> nSeq
      OR (_nLat <> nSeq AND UDINT_TO_DINT(_nLat - nSeq) > 0) THEN
	// 被更新的指令替代，或去使能/轴错误中止
	bAborted := TRUE;
	bActive := FALSE;
	bIssued := FALSE;
ELSE
	bActive := (_nLat = nSeq);
	bInVelocity := bActive AND _refSt.bInVelocity;
	IF NOT bActive THEN
		_nWaitLatch := _nWaitLatch + 1;
	END_IF
	IF NOT M_CoreAlive() OR _nWaitLatch > cMaxWaitLatch THEN
		bError := TRUE;
		nErrorId := GVL_Motion.cErrCoreNotRunning;
		bActive := FALSE;
		bIssued := FALSE;
	END_IF
END_IF
M_Update := TRUE;
