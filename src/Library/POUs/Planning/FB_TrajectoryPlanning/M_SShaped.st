// PATH: _root/Device/Plc Logic/Application/Library/POUs/Planning/FB_TrajectoryPlanning/M_SShaped
// === DECLARATION ===
METHOD M_SShaped : ST_SParam
VAR_INPUT
	fStartPos: LREAL;
	fEndPos: LREAL;
	fStartVelo: LREAL;
	fEndVelo: LREAL;
	fTargetVelo: LREAL;
	fTargetAcc: LREAL;
	fTargetJerk: LREAL;
END_VAR
VAR
	_nSign: INT;
	_fQ_0: LREAL;
	_fQ_1: LREAL;
	_fV_0: LREAL;
	_fV_1: LREAL;
	_fVmax: LREAL;
	_fVmin: LREAL;
	_fAmax: LREAL;
	_fAmin: LREAL;
	_fJmax: LREAL;
	_fJmin: LREAL;
	_fV_max: LREAL;
	_fV_min: LREAL;
	_fA_max: LREAL;
	_fA_min: LREAL;
	_fJ_max: LREAL;
	_fJ_min: LREAL;
	_fVmin_Cal: LREAL;
	_fAmax_Cal: LREAL;
	_fAmin_Cal: LREAL;
	_fTj1: LREAL;
	_fTj2: LREAL;
	_fTa: LREAL;
	_fTd: LREAL;
	_fTv: LREAL;
	///运行加速段加速度
	_fA_LimAcc: LREAL;
	///运行减速段加速度
	_fA_LimDec: LREAL;
	///运动最大速度
	_fVlim: LREAL;
	_fSa: LREAL;
	_fSd: LREAL;
	_fS: LREAL;
	_fT: LREAL;
	_fDelta: LREAL;
	_fDelta_1: LREAL;
	_fA_max4: LREAL;
	_fJ_max2: LREAL;
	_fA2J: LREAL;
	_fLmda: LREAL;
	_fA: LREAL;
	_fB: LREAL;
	_fC: LREAL;
	_fV: LREAL;
END_VAR

// === IMPLEMENTATION ===
_nSign:=LREAL_TO_INT((fEndPos-fStartPos)/ABS(fEndPos-fStartPos));

_fVmax:=fTargetVelo;
_fVmin:=-fTargetVelo;
_fAmax:=fTargetAcc;
_fAmin:=-fTargetAcc;
_fJmax:=fTargetJerk;
_fJmin:=-fTargetJerk;

_fQ_0:=fStartPos*_nSign;
_fQ_1:=fEndPos*_nSign;
_fV_0:=fStartVelo;
_fV_1:=fEndVelo;

_fV_max:=0.5*(_nSign+1)*_fVmax+0.5*(_nSign-1)*_fVmin;
_fV_min:=0.5*(_nSign+1)*_fVmin+0.5*(_nSign-1)*_fVmax;
_fA_max:=0.5*(_nSign+1)*_fAmax+0.5*(_nSign-1)*_fAmin;
_fA_min:=0.5*(_nSign+1)*_fAmin+0.5*(_nSign-1)*_fAmax;
_fJ_max:=0.5*(_nSign+1)*_fJmax+0.5*(_nSign-1)*_fJmin;
_fJ_min:=0.5*(_nSign+1)*_fJmin+0.5*(_nSign-1)*_fJmax;

(*****判断目标加速度是否可达******)
//加速段
_fVmin_Cal:=_fA_max*_fA_max/_fJ_max;
IF (ABS(_fV_max-_fV_0)>=_fVmin_Cal) THEN     //加速度可达
   _fTj1:=_fA_max/_fJ_max;
   _fTa:=(_fV_max-_fV_0)/_fA_max +_fTj1;
   IF (_fV_max<_fV_0)THEN 
	    _fTa:=ABS(_fV_max-_fV_0)/_fA_max +_fTj1;
   END_IF
   _fA_LimAcc:=_fA_max;
ELSE
   _fA_LimAcc:=SQRT(ABS(_fV_max-_fV_0)*_fJ_max);
   _fTj1:=_fA_LimAcc/_fJ_max;
   _fTa:=2*_fTj1;
END_IF
//减速段

IF (ABS(_fV_max-_fV_1)>=_fVmin_Cal) THEN     //加速度可达
   _fTj2:=_fA_max/_fJ_max;
   _fTd:=(_fV_max-_fV_1)/_fA_max +_fTj2;
   IF (_fV_max<_fV_1)THEN
	   _fTd:=ABS(_fV_max-_fV_1)/_fA_max +_fTj2;
   END_IF
   _fA_LimDec:=-_fA_max;
ELSE
   _fA_LimAcc:=SQRT(ABS(_fV_max-_fV_1)*_fJ_max);
   _fA_LimDec:=-_fA_LimAcc;
   _fTj2:=_fA_LimAcc/_fJ_max;
   _fTd:=2*_fTj2;
END_IF

// 匀速段时间计算
_fSa:=0.5*_fTa*(_fV_max+_fV_0);
_fSd:=0.5*_fTd*(_fV_max+_fV_1);
_fS:=_fQ_1-_fQ_0;
_fTv:=(FTS_LTrunc(_fS)-FTS_LTrunc(_fSa)-FTS_LTrunc(_fSd))/_fV_max;

(*********判断是否存在匀速段*********
1. fTa>=2*Tj1  加速段存在匀加速段，
   fTd>=2*Tj2  减速段存在匀减速段

2. fTa<2*Tj1 加速段不存在匀加速段
   fTd<2*Tj2 减速段不存在匀减速段
3. fTa<0 或 fTd<0 ,
   fTa<0 不存在加速段，只有减速段  
   fTd<0 不存在减速段，只有加速段 
******)

IF (_fTv>=0) THEN       //存在匀速段
	_fVlim:=_fV_max;
    _fT:=_fTa+_fTv+_fTd;
    
ELSE                   //不存在匀速段,即达不到设置的最大速度  假设最大加速度可达
	_fTj1:=_fA_max/_fJ_max;
    _fTj2:=_fTj1;
	_fTv:=0;
	_fA_max4:=_fA_max*_fA_max*_fA_max*_fA_max;
	_fJ_max2:=_fJ_max*_fJ_max;
	_fA :=2*_fA_max*(_fV_0+_fV_1)/_fJ_max;
	_fDelta:=_fA_max4/_fJ_max2+2*(_fV_0*_fV_0+_fV_1*_fV_1)+_fA_max*(4*_fS-_fA);
	
	_fA2J:=_fA_max*_fA_max/_fJ_max;
	_fV:=-0.5*_fA2J+0.5*SQRT(_fDelta);
	_fTa:=(0.5*_fA2J-_fV_0+0.5*SQRT(_fDelta))/_fA_max;
	_fTd:=(0.5*_fA2J-_fV_1+0.5*SQRT(_fDelta))/_fA_max;
	
	IF (_fTa>=2*_fTj1)AND(_fTd>=2*_fTj2) THEN     //加速段和减速段均能达到最大加速度
		_fA_LimAcc:=_fA_max;
		_fA_LimDec:=-_fA_max;
	    _fVlim:=_fV_0+_fA_max*(_fTa-_fTj1);
	    _fT:=_fTa+_fTv+_fTd;
	ELSIF (_fTa<0)OR(_fTd<0)THEN          //只有加速段或减速段
		IF (_fTa<0)THEN                  //只有减速段
			_fTa:=0;
			_fTj1:=0;
			_fA_LimAcc:=0;
			//_fVlim:=_fV_0;
			_fTd:=2*_fS/(_fV_0+_fV_1);
			_fB:=(_fV_0+_fV_1)*(_fV_0+_fV_1)*(_fV_1-_fV_0);
			_fDelta_1:=_fJ_max*_fJ_max*_fS*_fS+_fJ_max*_fB;
			_fC :=_fJ_max*(_fV_0+_fV_1);
			_fTj2:=(_fJ_max*_fS-SQRT(_fDelta_1))/_fC;
			_fA_LimDec:=-_fJ_max*_fTj2;
			_fVlim:=_fV_1-(_fTd-_fTj2)*_fA_LimDec;
		    _fT:=_fTa+_fTv+_fTd;
		ELSIF (_fTd<0)THEN             //只有加速段
			_fTd:=0;
			_fTj2:=0;
			_fA_LimDec:=0;
			//_fVlim:=_fV_1;
			_fTa:=2*_fS/(_fV_0+_fV_1);
			_fB:=(_fV_0+_fV_1)*(_fV_0+_fV_1)*(_fV_1-_fV_0);
			_fDelta_1:=_fJ_max*_fJ_max*_fS*_fS-_fJ_max*_fB;
			_fC :=_fJ_max*(_fV_0+_fV_1);
			_fTj1:=(_fJ_max*_fS-SQRT(_fDelta_1))/_fC;
			_fA_LimAcc:=_fJ_max*_fTj1;
			_fVlim:=_fV_0+(_fTa-_fTj1)*_fA_LimAcc;
			_fT:=_fTa+_fTv+_fTd;
		ELSE
			;
		END_IF
	
	ELSE
		WHILE((_fTa<2*_fTj1)OR(_fTd<2*_fTj2)) DO
			_fLmda:=0.9;
			_fA_max:=_fLmda*_fA_max;
			_fTj1:=_fA_max/_fJ_max;
            _fTj2:=_fTj1;
	        _fTv:=0;
	        _fA_max4:=_fA_max*_fA_max*_fA_max*_fA_max;
	        _fJ_max2:=_fJ_max*_fJ_max;
			_fA :=2*_fA_max*(_fV_0+_fV_1)/_fJ_max;
	        _fDelta:=_fA_max4/_fJ_max2+2*(_fV_0*_fV_0+_fV_1*_fV_1)+_fA_max*(4*_fS-_fA);
			_fA2J:=_fA_max*_fA_max/_fJ_max;
	        _fV:=-0.5*_fA2J+0.5*SQRT(_fDelta);
	        _fTa:=(0.5*_fA2J-_fV_0+0.5*SQRT(_fDelta))/_fA_max;
	        _fTd:=(0.5*_fA2J-_fV_1+0.5*SQRT(_fDelta))/_fA_max;
			IF (_fTa>=2*_fTj1)AND(_fTd>=2*_fTj2) THEN     //加速段和减速段均能达到最大加速度
				_fA_LimAcc:=_fA_max;
				_fA_LimDec:=-_fA_max;
				_fVlim:=_fV_0+_fA_max*(_fTa-_fTj1);
				_fT:=_fTa+_fTv+_fTd;
			    EXIT;
			ELSIF (_fTa<0)OR(_fTd<0)THEN        //只有加速段或减速段  
				IF (_fTa<0)THEN                //只有减速段
					_fTa:=0;
					_fTj1:=0;
					_fA_LimAcc:=0;
					//_fVlim:=_fV_0;
					_fTd:=2*_fS/(_fV_0+_fV_1);
					_fB:=(_fV_0+_fV_1)*(_fV_0+_fV_1)*ABS(_fV_1-_fV_0);
					_fDelta_1:=_fJ_max*_fJ_max*_fS*_fS+_fJ_max*_fB;
					_fC :=_fJ_max*(_fV_0+_fV_1);
					_fTj2:=(_fJ_max*_fS-SQRT(_fDelta_1))/_fC;
					IF (_fTj2<0)THEN 
						_fTj2:=(_fJ_max*_fS+SQRT(_fDelta_1))/_fC;
					END_IF
					_fA_LimDec:=-_fJ_max*_fTj2;
					_fVlim:=_fV_1-(_fTd-_fTj2)*_fA_LimDec;
					_fT:=_fTa+_fTv+_fTd;
				    EXIT;
				ELSIF (_fTd<0)THEN              //只有加速段
					_fTd:=0;
					_fTj2:=0;
					_fA_LimDec:=0;
					//_fVlim:=_fV_1;
					_fTa:=2*_fS/(_fV_0+_fV_1);
					_fB:=(_fV_0+_fV_1)*(_fV_0+_fV_1)*ABS(_fV_1-_fV_0);
					_fDelta_1:=_fJ_max*_fJ_max*_fS*_fS-_fJ_max*_fB;
					_fC :=_fJ_max*(_fV_0+_fV_1);
					_fTj1:=(_fJ_max*_fS-SQRT(_fDelta_1))/_fC;
					IF (_fTj1<0)THEN 
						_fTj1:=(_fJ_max*_fS+SQRT(_fDelta_1))/_fC;
					END_IF
					_fA_LimAcc:=_fJ_max*_fTj1;
					_fVlim:=_fV_0+(_fTa-_fTj1)*_fA_LimAcc;
					_fT:=_fTa+_fTv+_fTd;
					EXIT;
				ELSE
					;
				END_IF
			ELSE
				;
			END_IF
			
		END_WHILE
	
	END_IF
END_IF

M_SShaped.fQ_0:=_fQ_0*_nSign;
M_SShaped.fQ_1:=_fQ_1*_nSign;
M_SShaped.fV_0:=fStartVelo;
M_SShaped.fV_1:=fEndVelo;
M_SShaped.fAmax:=_fAmax;
M_SShaped.fAmin:=_fAmin;
M_SShaped.fJmax:=_fJmax;
M_SShaped.fJmin:=_fJmin;
M_SShaped.fA_LimAcc:=_fA_LimAcc;
M_SShaped.fA_LimDec:=_fA_LimDec;
M_SShaped.fVlim:=_fVlim;

M_SShaped.fTj1:=_fTj1;
M_SShaped.fTj2:=_fTj2;
M_SShaped.fTa:=_fTa;
M_SShaped.fTd:=_fTd;
M_SShaped.fTv:=_fTv;
M_SShaped.fT:=_fT;











