// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Mover/FTS_MCMoveModuloPos/A_Compose
// === IMPLEMENTATION ===
_stData.eType := E_McCmdType.MCMD_POSITION;
_stData.bRelative := FALSE;
_stData.bModulo := (stAxis.stAxisParam.stRoadParam.nSysType = 3);
IF eDirection = E_Direction.DIRECTION_NEGATIVE THEN
	_stData.nDirection := -1;
ELSE
	_stData.nDirection := 1;
END_IF
_stData.nTargetRoad := 0;
_stData.fTargetPos := fPosition;
_stData.fVelocity := ABS(fVelocity);
_stData.fAcc := ABS(fAcceleration);
_stData.fDec := ABS(fDeceleration);
_stData.fJerk := ABS(fJerk);
_stData.fGap := ABS(fGap);
_stData.bNoCollision := bCollsionNotValid;
_stData.stLink.bActive := FALSE;
_fLastPos := fPosition;
_fLastVel := fVelocity;
