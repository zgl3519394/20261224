// PATH: _root/Device/Plc Logic/Application/Library/POUs/Planning/FB_TrajectoryPlanning/M_Ploynom3
// === DECLARATION ===
METHOD M_Ploynom3 : ST_Polynom5Factor
VAR_INPUT
	fTheat_Start: LREAL;
	fTheat_End: LREAL;
END_VAR
VAR
	_fH: LREAL;
	_fQ0: LREAL;
	_fQ1: LREAL;
	_fV0: LREAL;
	_fV1: LREAL;
	_fAcc0: LREAL;
	_fAcc1: LREAL;
	_fQ: LREAL;
	_fV: LREAL;
	_fAcc: LREAL;
	_fA: LREAL;
	_fB: LREAL;
	_fC: LREAL;
	_fT2: LREAL;
	_fT3: LREAL;
	_fT4: LREAL;
	_fT5: LREAL;
	_fDealt: LREAL;
	_fDealTheat: LREAL;
	_stPolynom5Factor: ST_Polynom5Factor;
END_VAR

// === IMPLEMENTATION ===
// f=a0+a1*x+a2*x*x+a3*x*x*x,x时自变量，即主轴的位置
// 将主轴的预同步位置和同步位置区间归一化，x[0,1]
_fQ0:=strStartPoint.fPosition;
_fQ1:=strEndPoint.fPosition;

_fDealTheat:=fTheat_End-fTheat_Start;

_fV0:=strStartPoint.fVelocity;
_fV1:=strEndPoint.fVelocity;

_fH:=_fQ1-_fQ0;


_stPolynom5Factor.fA0:=_fQ0;
_stPolynom5Factor.fA1:=_fV0;

IF (_fDealTheat<>0)THEN 
	_fA:=3*_fH-(_fV1+2*_fV0)*_fDealTheat;
	_fT2:=_fDealTheat*_fDealTheat;
	_stPolynom5Factor.fA2:=_fA/_fT2;
	
	_fB:=-2*_fH+(_fV1+_fV0)*_fDealTheat;
	_fT3:=_fDealTheat*_fDealTheat*_fDealTheat;
	_stPolynom5Factor.fA3:=_fB/_fT3;
END_IF 
M_Ploynom3:=_stPolynom5Factor;
