// PATH: _root/Device/Plc Logic/Application/Library/POUs/Function/FC_PathTimeCalculation
// === DECLARATION ===
FUNCTION FC_PathTimeCalculation : ST_TimeRef
VAR_INPUT
	fTargetDdis: LREAL;
	fMinDis: LREAL;
	fAcc: LREAL;
	fVelo_S: LREAL;
	fVelo_E: LREAL;
END_VAR
VAR
	_fVelo: LREAL;
	_stTime: ST_TimeRef;
END_VAR

// === IMPLEMENTATION ===
IF (fTargetDdis<=fMinDis)THEN
	_fVelo:=fVelo_S+SQRT(fAcc*fTargetDdis);
	_stTime.fTa:=(_fVelo-fVelo_S)/fAcc;
	_stTime.fTv:=0;
	_stTime.fTd:=(_fVelo-fVelo_E)/fAcc;
	_stTime.fT3:=_stTime.fTa+_stTime.fTd;
	
ELSE
	_stTime.fTa:=(fVelo_E-fVelo_S)/fAcc;
	_stTime.fTv:=fTargetDdis/(fVelo_E-fVelo_S)-_stTime.fTa;
	_stTime.fTd:=_stTime.fTa;
	_stTime.fT3:=_stTime.fTa+_stTime.fTd+_stTime.fTv;

END_IF

FC_PathTimeCalculation:=_stTime;
