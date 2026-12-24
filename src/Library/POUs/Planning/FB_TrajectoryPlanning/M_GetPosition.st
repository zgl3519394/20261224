// PATH: _root/Device/Plc Logic/Application/Library/POUs/Planning/FB_TrajectoryPlanning/M_GetPosition
// === DECLARATION ===
METHOD M_GetPosition : ST_Point
VAR_INPUT
	fTime: LREAL;
	fTa: LREAL;
	fTv: LREAL;
	fTd: LREAL;
	fVeloStart: LREAL;
	fVeloEnd: LREAL;
	fTargetVelo: LREAL;
	fAccleration: LREAL;
	///02.21
	fDeceleration: LREAL;
	fInitalPos: LREAL;
	eDirection: E_Direction;
END_VAR
VAR
	_fT1: LREAL;
	_fT2: LREAL;
	_fT3: LREAL;
	_fVelo1: LREAL;
	_fVelo2: LREAL;
	_fDis1: LREAL;
	_fDis2: LREAL;
	_fDis3: LREAL;
	_fPostion: LREAL;
	_fVelocity: LREAL;
	_fAccleration: LREAL;
	_fTemp_t: LREAL;
END_VAR

// === IMPLEMENTATION ===
(*_fT1:= fTa;
_fT2:= fTv+fTa;
_fT3:= fTd+_fT2;   

IF(eDirection=E_Direction.DIRECTION_POSITIVE)THEN 
	IF(fTargetVelo>fVeloStart) THEN 
		_fVelo1:= fVeloStart+fAccleration*_fT1;
		_fDis1 := fVeloStart*_fT1+0.5*fAccleration*_fT1*_fT1+fInitalPos;
		
	ELSE
		_fVelo1 := fVeloStart-fAccleration*_fT1;
		_fDis1 := fVeloStart*_fT1-0.5*fAccleration*_fT1*_fT1+fInitalPos;
		
	END_IF
	_fVelo2:= _fVelo1;
	
	_fDis2 := _fDis1+_fVelo2*(_fT2-_fT1);
	IF(fTargetVelo<fVeloEnd) THEN
	   _fDis3 :=_fDis2+_fVelo2*(_fT3-_fT2)+0.5*fAccleration*(_fT3-_fT2)*(_fT3-_fT2);
	ELSE
		_fDis3 :=_fDis2+_fVelo2*(_fT3-_fT2)-0.5*fAccleration*(_fT3-_fT2)*(_fT3-_fT2);
	END_IF
	
	IF (fTime>_fT3)THEN
		
	   M_GetPosition.fPosition:=_fDis3;
	   M_GetPosition.fVelocity:=fVeloEnd;
	   M_GetPosition.fAccleration:=0.0;
	
	   RETURN;
	END_IF
	
	IF (fTime>=0)AND(fTime<=_fT1) THEN
			//temp_t = t;
			IF(fTargetVelo>fVeloStart) THEN
				_fAccleration := fAccleration;
			else
				_fAccleration := -fAccleration;
			END_IF
			_fVelocity := fVeloStart+_fAccleration*fTime;
			_fPostion := fVeloStart*fTime+0.5*_fAccleration*fTime*fTime+fInitalPos;
	ELSIF (fTime <= _fT2) THEN
			_fTemp_t  := fTime-_fT1;
			_fAccleration := 0.0;
			_fVelocity := _fVelo2;
			_fPostion := _fDis1+_fVelo2*_fTemp_t ;
	
	ELSE
			_fTemp_t  := fTime-_fT2;
			IF(fTargetVelo<fVeloEnd) THEN
				_fAccleration := fAccleration;
			else
				_fAccleration := -fAccleration;
			END_IF
		   _fVelocity := _fVelo2+_fAccleration*_fTemp_t ; 
		   _fPostion := _fDis2+_fVelo2*_fTemp_t+0.5*_fAccleration*_fTemp_t *_fTemp_t;      
	END_IF 
ELSE        //negative 
	IF(fTargetVelo>fVeloStart) THEN 
		 _fVelo1:= fVeloStart+fAccleration*_fT1;
		 _fDis1 := fInitalPos-(fVeloStart*_fT1+0.5*fAccleration*_fT1*_fT1);
		
	ELSE
		_fVelo1 := fVeloStart-fAccleration*_fT1;
		_fDis1 := fInitalPos-(fVeloStart*_fT1-0.5*fAccleration*_fT1*_fT1);
		
	END_IF
	_fVelo2:= _fVelo1;
	
	_fDis2 := _fDis1-_fVelo2*(_fT2-_fT1);
	IF(fTargetVelo<fVeloEnd) THEN
	   _fDis3 :=_fDis2-_fVelo2*(_fT3-_fT2)-0.5*fAccleration*(_fT3-_fT2)*(_fT3-_fT2);
	ELSE
		_fDis3 :=_fDis2-_fVelo2*(_fT3-_fT2)+0.5*fAccleration*(_fT3-_fT2)*(_fT3-_fT2);
	END_IF
	
	IF (fTime>_fT3)THEN
		
	   M_GetPosition.fPosition:=_fDis3;
	   M_GetPosition.fVelocity:=fVeloEnd;
	   M_GetPosition.fAccleration:=0.0;
	
	   RETURN;
	END_IF
	
	IF (fTime>=0)AND(fTime<=_fT1) THEN
			
			IF(fTargetVelo>fVeloStart) THEN
				_fAccleration := fAccleration;
			else
				_fAccleration := -fAccleration;
			END_IF
			_fVelocity := fVeloStart+_fAccleration*fTime;
			_fPostion := fInitalPos-(fVeloStart*fTime+0.5*_fAccleration*fTime*fTime);
	ELSIF (fTime <= _fT2) THEN
			_fTemp_t  := fTime-_fT1;
			_fAccleration := 0.0;
			_fVelocity := _fVelo2;
			_fPostion := _fDis1-_fVelo2*_fTemp_t ;
	
	ELSE
			_fTemp_t  := fTime-_fT2;
			IF(fTargetVelo<fVeloEnd) THEN
				_fAccleration := fAccleration;
			else
				_fAccleration := -fAccleration;
			END_IF
		   _fVelocity := _fVelo2+_fAccleration*_fTemp_t ; 
		   _fPostion := _fDis2-(_fVelo2*_fTemp_t+0.5*_fAccleration*_fTemp_t *_fTemp_t);      
	END_IF 

END_IF
M_GetPosition.fPosition:=_fPostion;
M_GetPosition.fVelocity:=_fVelocity;
M_GetPosition.fAccleration:=_fAccleration;*)

_fT1:= fTa;
_fT2:= fTv+fTa;
_fT3:= fTd+_fT2;   

IF(eDirection=E_Direction.DIRECTION_POSITIVE)THEN 
	IF(fTargetVelo>fVeloStart) THEN 
		_fVelo1:= fVeloStart+fAccleration*_fT1;
		_fDis1 := fVeloStart*_fT1+0.5*fAccleration*_fT1*_fT1+fInitalPos;
		
	ELSE
		//_fVelo1 := fVeloStart-fAccleration*_fT1;
		//_fDis1 := fVeloStart*_fT1-0.5*fAccleration*_fT1*_fT1+fInitalPos;
		_fVelo1 := fVeloStart-fDeceleration*_fT1;
		_fDis1 := fVeloStart*_fT1-0.5*fDeceleration*_fT1*_fT1+fInitalPos;
	END_IF
	_fVelo2:= _fVelo1;
	
	_fDis2 := _fDis1+_fVelo2*(_fT2-_fT1);
	IF(fTargetVelo<fVeloEnd) THEN
	   _fDis3 :=_fDis2+_fVelo2*(_fT3-_fT2)+0.5*fAccleration*(_fT3-_fT2)*(_fT3-_fT2);
	ELSE
		//_fDis3 :=_fDis2+_fVelo2*(_fT3-_fT2)-0.5*fAccleration*(_fT3-_fT2)*(_fT3-_fT2);
		_fDis3 :=_fDis2+_fVelo2*(_fT3-_fT2)-0.5*fDeceleration*(_fT3-_fT2)*(_fT3-_fT2);
	END_IF
	
	IF (fTime>_fT3)THEN
		
	   M_GetPosition.fPosition:=_fDis3;
	   M_GetPosition.fVelocity:=fVeloEnd;
	   M_GetPosition.fAccleration:=0.0;
	
	   RETURN;
	END_IF
	
	IF (fTime>=0)AND(fTime<=_fT1) THEN
			//temp_t = t;
			IF(fTargetVelo>fVeloStart) THEN
				_fAccleration := fAccleration;
			else
				//_fAccleration := -fAccleration;
			    _fAccleration := -fDeceleration;
			END_IF
			_fVelocity := fVeloStart+_fAccleration*fTime;
			_fPostion := fVeloStart*fTime+0.5*_fAccleration*fTime*fTime+fInitalPos;
	ELSIF (fTime <= _fT2) THEN
			_fTemp_t  := fTime-_fT1;
			_fAccleration := 0.0;
			_fVelocity := _fVelo2;
			_fPostion := _fDis1+_fVelo2*_fTemp_t ;
	
	ELSE
			_fTemp_t  := fTime-_fT2;
			IF(fTargetVelo<fVeloEnd) THEN
				_fAccleration := fAccleration;
			else
				//_fAccleration := -fAccleration;
				_fAccleration := -fDeceleration;
			END_IF
		   _fVelocity := _fVelo2+_fAccleration*_fTemp_t ; 
		   _fPostion := _fDis2+_fVelo2*_fTemp_t+0.5*_fAccleration*_fTemp_t *_fTemp_t;      
	END_IF 
ELSE        //negative 
	IF(fTargetVelo>fVeloStart) THEN 
		 _fVelo1:= fVeloStart+fAccleration*_fT1;
		 _fDis1 := fInitalPos-(fVeloStart*_fT1+0.5*fAccleration*_fT1*_fT1);
		
	ELSE
		//_fVelo1 := fVeloStart-fAccleration*_fT1;
		//_fDis1 := fInitalPos-(fVeloStart*_fT1-0.5*fAccleration*_fT1*_fT1);
		_fVelo1 := fVeloStart-fDeceleration*_fT1;
		_fDis1 := fInitalPos-(fVeloStart*_fT1-0.5*fDeceleration*_fT1*_fT1);
	END_IF
	_fVelo2:= _fVelo1;
	
	_fDis2 := _fDis1-_fVelo2*(_fT2-_fT1);
	IF(fTargetVelo<fVeloEnd) THEN
	   _fDis3 :=_fDis2-_fVelo2*(_fT3-_fT2)-0.5*fAccleration*(_fT3-_fT2)*(_fT3-_fT2);
	ELSE
		//_fDis3 :=_fDis2-_fVelo2*(_fT3-_fT2)+0.5*fAccleration*(_fT3-_fT2)*(_fT3-_fT2);
		_fDis3 :=_fDis2-_fVelo2*(_fT3-_fT2)+0.5*fDeceleration*(_fT3-_fT2)*(_fT3-_fT2);
	END_IF
	
	IF (fTime>_fT3)THEN
		
	   M_GetPosition.fPosition:=_fDis3;
	   M_GetPosition.fVelocity:=fVeloEnd;
	   M_GetPosition.fAccleration:=0.0;
	
	   RETURN;
	END_IF
	
	IF (fTime>=0)AND(fTime<=_fT1) THEN
			
			IF(fTargetVelo>fVeloStart) THEN
				_fAccleration := fAccleration;
			else
				//_fAccleration := -fAccleration;
				_fAccleration := -fDeceleration;
			END_IF
			_fVelocity := fVeloStart+_fAccleration*fTime;
			_fPostion := fInitalPos-(fVeloStart*fTime+0.5*_fAccleration*fTime*fTime);
	ELSIF (fTime <= _fT2) THEN
			_fTemp_t  := fTime-_fT1;
			_fAccleration := 0.0;
			_fVelocity := _fVelo2;
			_fPostion := _fDis1-_fVelo2*_fTemp_t ;
	
	ELSE
			_fTemp_t  := fTime-_fT2;
			IF(fTargetVelo<fVeloEnd) THEN
				_fAccleration := fAccleration;
			else
				//_fAccleration := -fAccleration;
				_fAccleration := -fDeceleration;
			END_IF
		   _fVelocity := _fVelo2+_fAccleration*_fTemp_t ; 
		   _fPostion := _fDis2-(_fVelo2*_fTemp_t+0.5*_fAccleration*_fTemp_t *_fTemp_t);      
	END_IF 

END_IF
M_GetPosition.fPosition:=_fPostion;
M_GetPosition.fVelocity:=_fVelocity;
M_GetPosition.fAccleration:=_fAccleration;
