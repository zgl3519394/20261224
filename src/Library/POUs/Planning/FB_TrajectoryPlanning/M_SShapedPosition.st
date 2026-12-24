// PATH: _root/Device/Plc Logic/Application/Library/POUs/Planning/FB_TrajectoryPlanning/M_SShapedPosition
// === DECLARATION ===
METHOD M_SShapedPosition : ST_Point
VAR_INPUT
	fTime: LREAL;
	stS_Parameter: ST_SParam;
END_VAR
VAR
	_nSign: INT;
	///加速段加加速时长
	_fTj1: LREAL;
	///减速段加加速度时长
	_fTj2: LREAL;
	_fTa: LREAL;
	_fTd: LREAL;
	_fTv: LREAL;
	_fT: LREAL;
	_fQ: LREAL;
	_fV: LREAL;
	_fA: LREAL;
	_fJ: LREAL;
	_fQ_0: LREAL;
	_fQ_1: LREAL;
	_fV_0: LREAL;
	_fV_1: LREAL;
	_fJmax: LREAL;
	_fJmin: LREAL;
	///运行时加速段最大加速度
	_fA_LimAcc: LREAL;
	///运行时减速段最大加速度
	_fA_LimDec: LREAL;
	_fVlim: LREAL;
END_VAR

// === IMPLEMENTATION ===
_fTj1:=stS_Parameter.fTj1;
_fTj2:=stS_Parameter.fTj2;
_fTa:=stS_Parameter.fTa;
_fTd:=stS_Parameter.fTd;
_fTv:=stS_Parameter.fTv;
_nSign:=LREAL_TO_INT((stS_Parameter.fQ_1-stS_Parameter.fQ_0)/ABS(stS_Parameter.fQ_1-stS_Parameter.fQ_0));
_fQ_0:=stS_Parameter.fQ_0*_nSign;
_fQ_1:=stS_Parameter.fQ_1*_nSign;
_fV_0:=stS_Parameter.fV_0;
_fV_1:=stS_Parameter.fV_1;
_fT:=_fTa+_fTv+_fTd;

_fJmax:=stS_Parameter.fJmax;
_fA_LimAcc:=stS_Parameter.fA_LimAcc;
_fA_LimDec:=stS_Parameter.fA_LimDec;
_fVlim:=stS_Parameter.fVlim;


//位置计算
IF (fTime>=0)AND (fTime<_fTj1)THEN                    //加加速段
	//_fJ:=_fJmax; 
	//_fA:=_fJmax*fTime;
	//_fV:=_fV_0+0.5*_fJmax*fTime*fTime;
	//_fQ:=_fQ_0+_fV_0*fTime+_fJmax*fTime*fTime*fTime/6;
	IF (_fVlim<_fV_0) THEN
		_fJ:=-_fJmax; 
		_fA:=-_fJmax*fTime;
		_fV:=_fV_0-0.5*_fJmax*fTime*fTime;
		_fQ:=_fQ_0+_fV_0*fTime-_fJmax*fTime*fTime*fTime/6;
	ELSE
		_fJ:=_fJmax; 
		_fA:=_fJmax*fTime;
		_fV:=_fV_0+0.5*_fJmax*fTime*fTime;
		_fQ:=_fQ_0+_fV_0*fTime+_fJmax*fTime*fTime*fTime/6;
	END_IF
	
ELSIF(fTime>=_fTj1)AND (fTime<(_fTa-_fTj1))THEN      //匀加速段
	_fJ:=0;
    //_fA:=_fJmax*_fTj1;
	//_fV:=_fV_0+_fA*(fTime-0.5*_fTj1);
	//_fQ:=_fQ_0+_fV_0*fTime+_fA*(3*fTime*fTime-3*_fTj1*fTime+_fTj1*_fTj1)/6;
	
	IF (_fVlim<_fV_0) THEN
		_fA:=-_fJmax*_fTj1;
		_fV:=_fV_0+_fA*(fTime-0.5*_fTj1);
	    _fQ:=_fQ_0+_fV_0*fTime+_fA*(3*fTime*fTime-3*_fTj1*fTime+_fTj1*_fTj1)/6;
	ELSE
		_fA:=_fJmax*_fTj1;
		_fV:=_fV_0+_fA*(fTime-0.5*_fTj1);
	    _fQ:=_fQ_0+_fV_0*fTime+_fA*(3*fTime*fTime-3*_fTj1*fTime+_fTj1*_fTj1)/6;
	END_IF
		
ELSIF(fTime>=(_fTa-_fTj1))AND (fTime<_fTa)THEN      //减加速段
	//_fJmin:=-_fJmax;
	//_fJ:=_fJmin;
    //_fA:=-_fJmin*(_fTa-fTime);
	//_fV:=_fVlim+0.5*_fJmin*(_fTa-fTime)*(_fTa-fTime);
	//_fQ:=_fQ_0+0.5*(_fV_0+_fVlim)*_fTa-_fVlim*(_fTa-fTime)-_fJmin*(_fTa-fTime)*(_fTa-fTime)*(_fTa-fTime)/6;
	
	IF (_fVlim<_fV_0) THEN
		_fJ:=_fJmax;
		_fA:=-_fJmax*(_fTa-fTime);
		_fV:=_fVlim+0.5*_fJmax*(_fTa-fTime)*(_fTa-fTime);
	    _fQ:=_fQ_0+0.5*(_fV_0+_fVlim)*_fTa-_fVlim*(_fTa-fTime)-_fJmax*(_fTa-fTime)*(_fTa-fTime)*(_fTa-fTime)/6;
	ELSE
	    _fJmin:=-_fJmax;
	    _fJ:=_fJmin;
        _fA:=-_fJmin*(_fTa-fTime);
		_fV:=_fVlim+0.5*_fJmin*(_fTa-fTime)*(_fTa-fTime);
	    _fQ:=_fQ_0+0.5*(_fV_0+_fVlim)*_fTa-_fVlim*(_fTa-fTime)-_fJmin*(_fTa-fTime)*(_fTa-fTime)*(_fTa-fTime)/6;
	END_IF
	
ELSIF(fTime>=_fTa)AND (fTime<(_fTa+_fTv))THEN       //匀速段
	_fJ:=0;
    _fA:=0;
	_fV:=_fVlim;
	_fQ:=_fQ_0+0.5*(_fV_0+_fVlim)*_fTa+_fVlim*(fTime-_fTa);
ELSIF(fTime>=(_fTa+_fTv))AND (fTime<(_fT-_fTd+_fTj2))THEN      //减加速段
	_fJmin:=-_fJmax;
	_fJ:=_fJmin;
    _fA:=_fJmin*(fTime-_fT+_fTd);
	_fV:=_fVlim+0.5*_fJmin*(fTime-_fT+_fTd)*(fTime-_fT+_fTd);
	_fQ:=_fQ_1-0.5*(_fV_1+_fVlim)*_fTd+_fVlim*(fTime-_fT+_fTd)+_fJmin*(fTime-_fT+_fTd)*(fTime-_fT+_fTd)*(fTime-_fT+_fTd)/6;

ELSIF(fTime>=(_fT-_fTd+_fTj2))AND (fTime<(_fT-_fTj2))THEN      //减匀减速段
	_fJmin:=-_fJmax;
	_fJ:=0;
    _fA:=_fJmin*_fTj2;
	_fV:=_fVlim+_fA*(fTime-_fT+_fTd-0.5*_fTj2);
	_fQ:=_fQ_1-0.5*(_fV_1+_fVlim)*_fTd+_fVlim*(fTime-_fT+_fTd)+_fA*(3*(fTime-_fT+_fTd)*(fTime-_fT+_fTd)-3*_fTj2*(fTime-_fT+_fTd)+_fTj2*_fTj2)/6;
	
ELSIF(fTime>=(_fT-_fTj2))AND (fTime<=_fT)THEN                  //减减速段
	
	_fJ:=_fJmax;
    _fA:=-_fJmax*(_fT-fTime);
	_fV:=_fV_1+0.5*_fJmax*(_fT-fTime)*(_fT-fTime);
	_fQ:=_fQ_1-_fV_1*(_fT-fTime)-_fJmax*(_fT-fTime)*(_fT-fTime)*(_fT-fTime)/6;
ELSE
	_fJ:=0;
	_fA:=0;
	_fV:=_fV_1;
	_fQ:=_fQ_1;
END_IF
M_SShapedPosition.fPosition:=_fQ*_nSign;
M_SShapedPosition.fVelocity:=_fV;
M_SShapedPosition.fAccleration:=_fA;
M_SShapedPosition.fbJerk:=_fJ;
