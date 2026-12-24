// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_OnlineGenerator/A_Output
// === IMPLEMENTATION ===
// 路径坐标 -> road 本地，写入与 V1 兼容的 stNcTOPLC / stAxisStatus 字段
IF _fOutV > 0 THEN
	_nHint := 1;
ELSIF _fOutV < 0 THEN
	_nHint := -1;
ELSE
	_nHint := 0;
END_IF
FC_SToRoad(stFrame := _stFrame, fS := _fOutS, nDirHint := _nHint, nRoadId => _nOutRoad, fPos => _fOutPos, fSegSign => _fOutSign);
IF _fV > 0 THEN
	_nHint := 1;
ELSIF _fV < 0 THEN
	_nHint := -1;
ELSE
	_nHint := 0;
END_IF
FC_SToRoad(stFrame := _stFrame, fS := _fS, nDirHint := _nHint, nRoadId => _nRawRoad, fPos => _fRawPos, fSegSign => _fRawSign);

_fLen := 0;
FOR _i := 1 TO MIN(_stFrame.nSegCount, GVL_Motion.cMaxSeg) DO
	IF _stFrame.aSeg[_i].nRoadId = _nOutRoad THEN
		_fLen := _stFrame.aSeg[_i].fLength;
	END_IF
END_FOR

IF _nOutRoad = _nLastWrittenRoad THEN
	stAxis.stNcTOPLC.fDealtPos := ABS(_fOutPos - _fLastWrittenPos);
ELSE
	stAxis.stNcTOPLC.fDealtPos := ABS(_fOutV) * _dt;
END_IF
IF _nOutRoad <> 0 THEN
	stAxis.stNcTOPLC.nCuRoadID := _nOutRoad;
END_IF
stAxis.stNcTOPLC.fActPos := _fOutPos;
stAxis.stNcTOPLC.fSetPos := _fOutPos;
stAxis.stNcTOPLC.fSetVelo := _fOutSign * _fOutV;
stAxis.stNcTOPLC.fActVelo := ABS(_fOutV);
stAxis.stNcTOPLC.fSetAcc := _fOutSign * _fOutA;
IF _fLen > 0 THEN
	stAxis.stNcTOPLC.fModuloFactor := _fLen;
END_IF
IF _stFrame.bCyclic AND _fLen > 0 THEN
	_fRingTurns := FC_FloorL(_fOutPos / _fLen);
	stAxis.stNcTOPLC.nModuloSetTurns := LREAL_TO_DINT(_fRingTurns);
	stAxis.stNcTOPLC.fModuloSetPos := FTS_ModAbs(_fOutPos, _fLen);
ELSE
	stAxis.stNcTOPLC.fModuloSetPos := ABS(_fOutPos);
END_IF
IF _bCmdActive AND _stCmd.eType = E_McCmdType.MCMD_POSITION THEN
	FC_SToRoad(stFrame := _stFrame, fS := _fTargetS, nDirHint := 0, nRoadId => _nTgtRoad, fPos => _fTgtPos, fSegSign => _fSegSignTmp);
	stAxis.stNcTOPLC.fTargetPos := _fTgtPos;
END_IF

_bMoving := (_fV <> 0) OR (_nSettle < _nWin);
IF _bMoving THEN
	stAxis.stNcTOPLC.nAxisState := 6;
	_nMoveCounter := _nMoveCounter + 1;
ELSE
	stAxis.stNcTOPLC.nAxisState := 2;
	_nMoveCounter := 0;
END_IF
stAxis.stAxisStatus.nNcCycleCounter := _nMoveCounter;
IF stAxis.stAxisStatus.bEnabled THEN
	stAxis.stAxisStatus.nNcCycleCounter_WP := stAxis.stAxisStatus.nNcCycleCounter_WP + 1;
ELSE
	stAxis.stAxisStatus.nNcCycleCounter_WP := 0;
END_IF
IF _fOutSign * _fOutV > cEps THEN
	stAxis.stAxisStatus.bPositiveDirection := TRUE;
	stAxis.stAxisStatus.bNegativeDirection := FALSE;
ELSIF _fOutSign * _fOutV < -cEps THEN
	stAxis.stAxisStatus.bPositiveDirection := FALSE;
	stAxis.stAxisStatus.bNegativeDirection := TRUE;
END_IF
stAxis.stAxisStatus.bAccelerating := _bMoving AND (_fOutA * _fOutV > cEps);
stAxis.stAxisStatus.bDecelerating := _bMoving AND (_fOutA * _fOutV < -cEps);
stAxis.stAxisStatus.bConstantVelocity := _bMoving AND NOT stAxis.stAxisStatus.bAccelerating AND NOT stAxis.stAxisStatus.bDecelerating;
stAxis.stAxisStatus.bDiscreteMotion := _bCmdActive AND (_stCmd.eType = E_McCmdType.MCMD_POSITION OR _stCmd.eType = E_McCmdType.MCMD_HALT);
stAxis.stAxisStatus.bContinuousMotion := _bCmdActive AND _stCmd.eType = E_McCmdType.MCMD_VELOCITY;
stAxis.stAxisStatus.bMoving := _bMoving;
_fLastWrittenPos := _fOutPos;
_nLastWrittenRoad := _nOutRoad;

// 完成判断
_bInVel := FALSE;
IF _bCmdActive THEN
	CASE _stCmd.eType OF
		E_McCmdType.MCMD_POSITION:
			IF _fV = 0 AND ABS(_fTargetS - _fS) <= cEps AND _nSettle >= _nWin THEN
				M_Done();
			END_IF
		E_McCmdType.MCMD_HALT, E_McCmdType.MCMD_STOP:
			IF _fV = 0 AND _nSettle >= _nWin THEN
				M_Done();
			END_IF
		E_McCmdType.MCMD_VELOCITY:
			_bInVel := ABS(ABS(_fV) - _fVmax) < cEps AND _nConstVel >= _nWin;
	END_CASE
END_IF

stExt.stStatus.bBusy := _bCmdActive;
stExt.stStatus.bInVelocity := _bInVel;
stExt.stStatus.bStandstill := NOT _bMoving;
stExt.stStatus.bEmergency := _bEmg;
stExt.stStatus.bBarrierLimited := _bLimited;
stExt.stStatus.fRawS := _fS;
stExt.stStatus.fRawV := _fV;
stExt.stStatus.fOutS := _fOutS;
stExt.stStatus.fOutV := _fOutV;
stExt.stStatus.fTargetS := _fTargetS;
stExt.stStatus.nFrameSegCount := _stFrame.nSegCount;
