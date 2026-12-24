// PATH: _root/Device/Plc Logic/Application/Library/POUs/Function/FC_GetDecPosition
// === DECLARATION ===
FUNCTION FC_GetDecPosition : ST_Point
VAR_INPUT
	fTime: LREAL;
	///fTa             :LREAL;
	///fTv             :LREAL;
	fTd: LREAL;
	fVeloStart: LREAL;
	fVeloEnd: LREAL;
	///fTargetVelo     :LREAL;
	fDec: LREAL;
	fInitalPos: LREAL;
	eDirection: E_Direction;
END_VAR
VAR
	_fDec: LREAL;
	_fVelocity: LREAL;
	_fPosition: LREAL;
END_VAR

// === IMPLEMENTATION ===
_fDec := fDec ;
_fVelocity := fVeloStart-_fDec*fTime;
IF(eDirection=E_Direction.DIRECTION_POSITIVE)THEN 
   _fPosition:=fInitalPos+fVeloStart*fTime-0.5*_fDec*fTime*fTime;
ELSE
	 _fPosition:=fInitalPos-(fVeloStart*fTime-0.5*_fDec*fTime*fTime);
END_IF
FC_GetDecPosition.fPosition:= _fPosition;
FC_GetDecPosition.fVelocity:= _fVelocity;
FC_GetDecPosition.fDeceleration:= fDec ;
