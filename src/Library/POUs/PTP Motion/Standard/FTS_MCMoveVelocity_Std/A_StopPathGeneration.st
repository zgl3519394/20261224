// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Standard/FTS_MCMoveVelocity_Std/A_StopPathGeneration
// === IMPLEMENTATION ===
(*_fPostion:=0.5*stAxis.stNcTOPLC.fActVelo*stAxis.stNcTOPLC.fActVelo/_fDec;
//_fPostion:=0.5*stAxis.stNcTOPLC.fActVelo*stAxis.stNcTOPLC.fActVelo/stAxis.stAxisParam.stDynamicDefault.fMaxDeceleration;
IF stAxis.stAxisStatus.bPositiveDirection THEN
	 stAxis.stPLCTONC.stEndPosition.fPosition:=_fPostion+stAxis.stNcTOPLC.fActPos;
ELSE
	stAxis.stPLCTONC.stEndPosition.fPosition:=stAxis.stNcTOPLC.fActPos-_fPostion;
END_IF

stAxis.stPLCTONC.fTargetVelocity:=stAxis.stNcTOPLC.fActVelo;
stAxis.stPLCTONC.stEndPosition.fVelocity:=0;
stAxis.stPLCTONC.stEndPosition.fAccleration:=_fDec;
stAxis.stPLCTONC.stEndPosition.fDeceleration:=_fDec;*)


_fPostion:=0.5*stAxis.stNcTOPLC.fActVelo*stAxis.stNcTOPLC.fActVelo/_fDec;
IF (fJerk=0)THEN
		IF stAxis.stAxisStatus.bPositiveDirection THEN
			stAxis.stPLCTONC.stEndPosition.fPosition:=_fPostion+stAxis.stNcTOPLC.fActPos;
		ELSE
			stAxis.stPLCTONC.stEndPosition.fPosition:=stAxis.stNcTOPLC.fActPos-_fPostion;
		END_IF
		
		stAxis.stPLCTONC.fTargetVelocity:=stAxis.stNcTOPLC.fActVelo;
		stAxis.stPLCTONC.stEndPosition.fVelocity:=0;
		stAxis.stPLCTONC.stEndPosition.fAccleration:=fDeceleration;
		stAxis.stPLCTONC.stEndPosition.fDeceleration:=fDeceleration;
ELSE
	    _fA_max:=fDeceleration;
		_fJ_max:=fJerk;
	    _fVmin_Cal:=_fA_max*_fA_max/_fJ_max;
		_fV_max:=stAxis.stNcTOPLC.fActVelo;
		IF (_fV_max>=_fVmin_Cal) THEN     //加速度可达
           _fTj:=_fA_max/_fJ_max;
           _fTd:=_fV_max/_fA_max +_fTj;
        ELSE
			_fA_Lim:=SQRT(_fV_max*_fJ_max);
			_fTj:=_fA_Lim/_fJ_max;
			_fTd:=2*_fTj;
        END_IF
		_fSSshaped_Postion:=0.5*_fTd*_fV_max;
	    stAxis.stPLCTONC.stStartPosition.fPosition:=stAxis.stNcTOPLC.fActPos;
		stAxis.stPLCTONC.stStartPosition.fVelocity:=stAxis.stNcTOPLC.fActVelo;
		stAxis.stPLCTONC.stStartPosition.fAccleration:=fDeceleration;
		stAxis.stPLCTONC.stStartPosition.fDeceleration:=fDeceleration;
		stAxis.stPLCTONC.stStartPosition.fbJerk:=fJerk ;
		IF stAxis.stAxisStatus.bPositiveDirection THEN
			stAxis.stPLCTONC.stEndPosition.fPosition:=_fSSshaped_Postion+stAxis.stNcTOPLC.fActPos;
		ELSE
			stAxis.stPLCTONC.stEndPosition.fPosition:=stAxis.stNcTOPLC.fActPos-_fSSshaped_Postion;
		END_IF
		
		stAxis.stPLCTONC.fTargetVelocity:=stAxis.stNcTOPLC.fActVelo;
		stAxis.stPLCTONC.stEndPosition.fVelocity:=0;
		stAxis.stPLCTONC.stEndPosition.fAccleration:=fDeceleration;
		stAxis.stPLCTONC.stEndPosition.fDeceleration:=fDeceleration;
		stAxis.stPLCTONC.stEndPosition.fbJerk:=fJerk ;
END_IF
