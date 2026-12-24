// PATH: _root/Device/Plc Logic/Application/Library/POUs/Planning/FB_TrajectoryPlanning/M_TShaped
// === DECLARATION ===
METHOD M_TShaped : ST_TimeRef
VAR_INPUT
	fVeloStart: LREAL;
	fVeloEnd: LREAL;
	fTargetVelo: LREAL;
	fDistance: LREAL;
	fAccleration: LREAL;
	fDeceleration: LREAL;
END_VAR
VAR
	_fTempVe_S: LREAL;
	_fTempVe_E: LREAL;
	_fVe_S: LREAL;
	_fVe_E: LREAL;
	_fT: LREAL;
	_fT1: LREAL;
	_fDisMin: LREAL;
	_fT_Min: LREAL;
	_fAcc: LREAL;
	_fVelo: LREAL;
	_fAccDis: LREAL;
	///_fAcc        :LREAL;
	_fT11: LREAL;
	_fT12: LREAL;
	_fT13: LREAL;
	_fD: LREAL;
	_fA: LREAL;
	_fB: LREAL;
	_fC: LREAL;
END_VAR

// === IMPLEMENTATION ===
(*_fTempVe_S := fVeloStart;
_fTempVe_E := fVeloEnd;
_fVe_S := MIN(_fTempVe_S,_fTempVe_E);
_fVe_E := MAX(_fTempVe_S,_fTempVe_E);


IF (fAccleration<>0)THEN
   _fT:= (_fVe_E-_fVe_S)/fAccleration;
   
END_IF
_fDisMin:= 0.5*_fT*(_fVe_S+_fVe_E);
IF (fDistance=0) OR (fDeceleration=0)OR (fAccleration=0)OR (fTargetVelo=0)THEN 
	RETURN;
END_IF

IF(fDistance<=_fDisMin)  THEN   
	_fT_Min  := 2*fDistance/(_fVe_S+_fVe_E);
	_fTa := _fT_Min/2;
	_fTd := _fT_Min/2;
	_fTv := 0;
	_fAcc  := (_fVe_E-_fVe_S)/_fT_Min;
	_fVelo  := (_fVe_E+_fVe_S)/2;
			
ELSIF(fTargetVelo<=_fVe_S) THEN
    _fTa := (_fVe_S-fTargetVelo)/fDeceleration;
    _fTd := (_fVe_E-fTargetVelo)/fAccleration;
    _fAccDis := (_fVe_S+fTargetVelo)*_fTa/2+(fTargetVelo+_fVe_E)*_fTd/2;
    IF (_fAccDis>fDistance)  THEN
               
			    _fD := _fVe_S/fAccleration-_fVe_E/fAccleration;
                _fA := -2*fAccleration;
                _fB := 2*_fVe_S-2*fAccleration*_fD+2*_fVe_E;
                _fC := _fD*(_fVe_S+_fVe_E)-2*fDistance;
                _fTd:= (-_fB+SQRT(_fB*_fB-4*_fA*_fC))/(2*_fA);
                _fTa:= _fTd+_fD;
                _fTv:= 0.0; 
     ELSE
         _fTv := (fDistance-(_fVe_S+fTargetVelo)*_fTa/2-(_fVe_E+fTargetVelo)*_fTd/2)/fTargetVelo;
     END_IF
ELSIF ((fTargetVelo<=_fVe_E)AND(fTargetVelo>=_fVe_S)) THEN 
            _fTa := (fTargetVelo-_fVe_S)/fAccleration;
            _fTd := (_fVe_E-fTargetVelo)/fDeceleration;
            _fAccDis := (_fVe_S+_fVe_E)*(_fTa+_fTd )/2;
			
            IF (_fAccDis>fDistance)THEN
                _fT1:= 2*fDistance/(_fVe_E+_fVe_S);
                _fAcc:=(_fVe_E-_fVe_S)/_fT1;
                _fTa := (fTargetVelo-_fVe_S)/_fAcc;
                _fTd := (_fVe_E-fTargetVelo)/_fAcc;
                _fTv := 0.0;
            else
                _fTv := (fDistance-(fTargetVelo+_fVe_S)*_fTa/2-(fTargetVelo+_fVe_E)*_fTd/2)/fTargetVelo;
            END_IF
ELSE

			_fTa := (fTargetVelo-_fVe_S)/fAccleration;
            _fTd := (fTargetVelo-_fVe_E)/fDeceleration;
            _fAccDis := (fTargetVelo+_fVe_S)*_fTa*0.5+(fTargetVelo+_fVe_E)*_fTd*0.5;
            
            IF (_fAccDis>fDistance)THEN
                _fD := _fVe_E/fAccleration-_fVe_S/fAccleration;
                _fA := 2*fAccleration;
                _fB := _fVe_S+3*_fVe_E+fAccleration*_fD;
                _fC := _fD*(_fVe_S+_fVe_E)-2*fDistance;
                _fTd := (-_fB+SQRT(_fB*_fB-4*_fA*_fC))/(2*_fA);
                _fTa:= _fTd+_fD;
                _fTv:= 0.0;  
                  
            else
                _fTv := (fDistance-(fTargetVelo+_fVe_S)*_fTa*0.5-(fTargetVelo+_fVe_E)*_fTd*0.5)/fTargetVelo;
               
            END_IF     
END_IF
IF (_fTempVe_S>_fTempVe_E)THEN
    _fT11 := _fTa;
    _fT12 := _fTv;
    _fT13 := _fTd;
    _fTa := _fT13;
    _fTv := _fT12; 
    _fTd := _fT11;
END_IF 
M_TShaped.fTa:= _fTa;
M_TShaped.fTv:= _fTv;
M_TShaped.fTd:= _fTd;
M_TShaped.fT1:= _fTa;
M_TShaped.fT2:= _fTa+_fTv;
M_TShaped.fT3:= _fTa+_fTv+_fTd;*)


_fTempVe_S := fVeloStart;
_fTempVe_E := fVeloEnd;
//_fVe_S := MIN(_fTempVe_S,_fTempVe_E);
//_fVe_E := MAX(_fTempVe_S,_fTempVe_E);
_fVe_S :=_fTempVe_S;
_fVe_E :=_fTempVe_E;


IF (_fVe_S<=_fVe_E)THEN
	IF (fAccleration<>0)THEN
	   _fT:= (_fVe_E-_fVe_S)/fAccleration;
	   
	END_IF
	_fDisMin:= 0.5*_fT*(_fVe_S+_fVe_E);
	IF (fDistance=0) OR (fDeceleration=0)OR (fAccleration=0)OR (fTargetVelo=0)THEN 
		RETURN;
	END_IF
	
	IF(fDistance<=_fDisMin)  THEN   
		_fT_Min  := 2*fDistance/(_fVe_S+_fVe_E);
		_fTa := _fT_Min/2;
		_fTd := _fT_Min/2;
		_fTv := 0;
		_fAcc  := (_fVe_E-_fVe_S)/_fT_Min;
		_fVelo  := (_fVe_E+_fVe_S)/2;
				
	ELSIF(fTargetVelo<=_fVe_S) THEN
		_fTa := (_fVe_S-fTargetVelo)/fDeceleration;
		_fTd := (_fVe_E-fTargetVelo)/fAccleration;
		_fAccDis := (_fVe_S+fTargetVelo)*_fTa/2+(fTargetVelo+_fVe_E)*_fTd/2;
		IF (_fAccDis>fDistance)  THEN
				   
					(*_fD := _fVe_S/fAccleration-_fVe_E/fAccleration;
					_fA := -2*fAccleration;
					_fB := 2*_fVe_S-2*fAccleration*_fD+2*_fVe_E;
					_fC := _fD*(_fVe_S+_fVe_E)-2*fDistance;
					_fTd:= (-_fB+SQRT(_fB*_fB-4*_fA*_fC))/(2*_fA);
					_fTa:= _fTd+_fD;
					_fTv:= 0.0; *)
					_fA:=fAccleration+fDeceleration;
					_fB := fAccleration*_fVe_S*_fVe_S+fDeceleration*_fVe_E*_fVe_E-2*fDistance*fDeceleration*fDeceleration;
					_fC := SQRT(_fB/_fA);
					_fVelo  := _fC;  
					_fTa:=(_fVe_S-_fVelo)/fDeceleration;
					_fTd:=(_fVe_E-_fVelo)/fAccleration;
					_fTv:= 0.0;
		 ELSE
			 _fTv := (fDistance-(_fVe_S+fTargetVelo)*_fTa/2-(_fVe_E+fTargetVelo)*_fTd/2)/fTargetVelo;
		 END_IF
	ELSIF ((fTargetVelo<=_fVe_E)AND(fTargetVelo>=_fVe_S)) THEN 
				_fTa := (fTargetVelo-_fVe_S)/fAccleration;
				_fTd := (_fVe_E-fTargetVelo)/fAccleration;
				_fAccDis := (_fVe_S+_fVe_E)*(_fTa+_fTd )/2;
				
				IF (_fAccDis>fDistance)THEN
					(*_fT1:= 2*fDistance/(_fVe_E+_fVe_S);
					_fAcc:=(_fVe_E-_fVe_S)/_fT1;
					_fTa := (fTargetVelo-_fVe_S)/_fAcc;
					_fTd := (_fVe_E-fTargetVelo)/_fAcc;
					_fTv := 0.0;*)
					
					_fTa:=0.5*(_fVe_E-_fVe_S)/fAccleration;
					_fTd:=0.5*(_fVe_E-_fVe_S)/fAccleration;
					_fTv:= 0.0; 
				else
					_fTv := (fDistance-(fTargetVelo+_fVe_S)*_fTa/2-(fTargetVelo+_fVe_E)*_fTd/2)/fTargetVelo;
				END_IF
	ELSE
	
				_fTa := (fTargetVelo-_fVe_S)/fAccleration;
				_fTd := (fTargetVelo-_fVe_E)/fDeceleration;
				_fAccDis := (fTargetVelo+_fVe_S)*_fTa*0.5+(fTargetVelo+_fVe_E)*_fTd*0.5;
				
				IF (_fAccDis>fDistance)THEN
					//_fD := _fVe_E/fAccleration-_fVe_S/fAccleration;
					//_fA := 2*fAccleration;
					//_fB := _fVe_S+3*_fVe_E+fAccleration*_fD;
					//_fC := _fD*(_fVe_S+_fVe_E)-2*fDistance;
				   // _fTd := (-_fB+SQRT(_fB*_fB-4*_fA*_fC))/(2*_fA);
				   // _fTa:= _fTd+_fD;
				   // _fTv:= 0.0;  
					_fA:=fAccleration+fDeceleration;
					_fB := 2*fDistance*fDeceleration*fAccleration+fDeceleration*_fVe_S*_fVe_S+fAccleration*_fVe_E*_fVe_E;
					_fC := SQRT(_fB/_fA);
					_fVelo  := _fC;  
					_fTa:=(_fVelo-_fVe_S)/fAccleration;
					_fTd:=(_fVelo-_fVe_E)/fDeceleration;
					_fTv:= 0.0;  
				else
					_fTv := (fDistance-(fTargetVelo+_fVe_S)*_fTa*0.5-(fTargetVelo+_fVe_E)*_fTd*0.5)/fTargetVelo;
				   
				END_IF     
	END_IF
(*IF (_fTempVe_S>_fTempVe_E)THEN
    _fT11 := _fTa;
    _fT12 := _fTv;
    _fT13 := _fTd;
    _fTa := _fT13;
    _fTv := _fT12; 
    _fTd := _fT11;
END_IF *)
ELSE
	IF (fAccleration<>0)THEN
	   //_fT:= (_fVe_E-_fVe_S)/fAccleration;
	   _fT:= (_fVe_S-_fVe_E)/fAccleration;
	END_IF
	_fDisMin:= 0.5*_fT*(_fVe_S+_fVe_E);
	IF (fDistance=0) OR (fDeceleration=0)OR (fAccleration=0)OR (fTargetVelo=0)THEN 
		RETURN;
	END_IF
	IF(fDistance<=_fDisMin)  THEN   
		
		(*_fT_Min  := 2*fDistance/(_fVe_S+_fVe_E);
		_fTa := _fT_Min/2;
		_fTd := _fT_Min/2;
		_fTv := 0;
		_fAcc  := (_fVe_S-_fVe_E)/_fT_Min;
		_fVelo  := (_fVe_E+_fVe_S)/2;
		//**********04.24 
		IF (fTargetVelo<=_fVe_S)THEN
			_fTa := 0;
			_fTd:=2*fDistance/_fVe_S;
			_fTv := 0;
		    _fAcc := _fVe_S/_fTd;
			IF _fAcc>50000000 THEN 
				_fAcc:=50000000;
			END_IF
		END_IF*)
		//************* 04.24	
		// 04.25 
		_fTa := 0;
		//_fTd:=2*fDistance/_fVe_S;  //05.26
		_fTd:=2*fDistance/(_fVe_S+_fVe_E);  //05.26
		_fTv := 0;
		_fAcc := _fVe_S/_fTd;
		//04.25  
			
	ELSIF(fTargetVelo<=_fVe_E) THEN
		_fTa := (_fVe_S-fTargetVelo)/fDeceleration;
		_fTd := (_fVe_E-fTargetVelo)/fAccleration;
		_fAccDis := (_fVe_S+fTargetVelo)*_fTa/2+(fTargetVelo+_fVe_E)*_fTd/2;
		IF (_fAccDis>fDistance)  THEN
				   
					(*_fD := _fVe_S/fAccleration-_fVe_E/fAccleration;
					_fA := -2*fAccleration;
					_fB := 2*_fVe_S-2*fAccleration*_fD+2*_fVe_E;
					_fC := _fD*(_fVe_S+_fVe_E)-2*fDistance;
					_fTd:= (-_fB+SQRT(_fB*_fB-4*_fA*_fC))/(2*_fA);
					_fTa:= _fTd+_fD;
					_fTv:= 0.0; *)
					_fA:=fAccleration+fDeceleration;
					_fB := fAccleration*_fVe_S*_fVe_S+fDeceleration*_fVe_E*_fVe_E-2*fDistance*fAccleration*fDeceleration;
					_fC := SQRT(_fB/_fA);
					_fVelo  := _fC;  
					_fTa:=(_fVe_S-_fVelo)/fDeceleration;
					_fTd:=(_fVe_E-_fVelo)/fAccleration;
					_fTv:= 0.0;
		 ELSE
			 _fTv := (fDistance-(_fVe_S+fTargetVelo)*_fTa/2-(_fVe_E+fTargetVelo)*_fTd/2)/fTargetVelo;
		 END_IF
	ELSIF ((fTargetVelo<=_fVe_S)AND(fTargetVelo>=_fVe_E)) THEN 
				_fTa := (_fVe_S-fTargetVelo)/fDeceleration;
				_fTd := (fTargetVelo-_fVe_E)/fDeceleration;
				_fAccDis := (_fVe_S+_fVe_E)*(_fTa+_fTd )/2;
				
				IF (_fAccDis>fDistance)THEN
					(*_fT1:= 2*fDistance/(_fVe_E+_fVe_S);
					_fAcc:=(_fVe_E-_fVe_S)/_fT1;
					_fTa := (fTargetVelo-_fVe_S)/_fAcc;
					_fTd := (_fVe_E-fTargetVelo)/_fAcc;
					_fTv := 0.0;*)
					_fTa:=0.5*(_fVe_S-_fVe_E)/fDeceleration;
					_fTd:=0.5*(_fVe_S-_fVe_E)/fDeceleration;
					_fTv:= 0.0; 
				else
					_fTv := (fDistance-(fTargetVelo+_fVe_S)*_fTa/2-(fTargetVelo+_fVe_E)*_fTd/2)/fTargetVelo;
				END_IF
	ELSE
	
				_fTa := (fTargetVelo-_fVe_S)/fAccleration;
				_fTd := (fTargetVelo-_fVe_E)/fDeceleration;
				_fAccDis := (fTargetVelo+_fVe_S)*_fTa*0.5+(fTargetVelo+_fVe_E)*_fTd*0.5;
				
				IF (_fAccDis>fDistance)THEN
					//_fD := _fVe_E/fAccleration-_fVe_S/fAccleration;
					//_fA := 2*fAccleration;
					//_fB := _fVe_S+3*_fVe_E+fAccleration*_fD;
					//_fC := _fD*(_fVe_S+_fVe_E)-2*fDistance;
				   // _fTd := (-_fB+SQRT(_fB*_fB-4*_fA*_fC))/(2*_fA);
				   // _fTa:= _fTd+_fD;
				   // _fTv:= 0.0;  
					_fA:=fAccleration+fDeceleration;
					_fB := 2*fDistance*fAccleration*fDeceleration+fDeceleration*_fVe_S*_fVe_S+fAccleration*_fVe_E*_fVe_E;
					_fC := SQRT(_fB/_fA);
					_fVelo  := _fC;  
					_fTa:=(_fVelo-_fVe_S)/fAccleration;
					_fTd:=(_fVelo-_fVe_E)/fDeceleration;
					_fTv:= 0.0;  
				else
					_fTv := (fDistance-(fTargetVelo+_fVe_S)*_fTa*0.5-(fTargetVelo+_fVe_E)*_fTd*0.5)/fTargetVelo;
				   
				END_IF     
	END_IF
END_IF

M_TShaped.fTa:= _fTa;
M_TShaped.fTv:= _fTv;
M_TShaped.fTd:= _fTd;
M_TShaped.fT1:= _fTa;
M_TShaped.fT2:= _fTa+_fTv;
M_TShaped.fT3:= _fTa+_fTv+_fTd;




