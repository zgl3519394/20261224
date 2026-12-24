// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Mover/FTS_MCMoveAbsolute/A_Compose
// === IMPLEMENTATION ===
_stData.eType := E_McCmdType.MCMD_POSITION;
_stData.bRelative := FALSE;
_stData.bModulo := FALSE;
_stData.nDirection := 0;
_stData.nTargetRoad := nRoadID;
_nLastRoad := nRoadID;
_stData.fTargetPos := fPosition;
_stData.fDistance := 0;
_stData.fVelocity := ABS(fVelocity);
_stData.fAcc := ABS(fAcceleration);
_stData.fDec := ABS(fDeceleration);
_stData.fJerk := ABS(fJerk);
_stData.fGap := ABS(fGap);
_stData.bNoCollision := bCollsionNotValid;
_stData.stLink.bActive := FALSE;
_fLastPos := fPosition;
_fLastVel := fVelocity;
_fLastAcc := fAcceleration;
_fLastDec := fDeceleration;
_fLastGap := fGap;
