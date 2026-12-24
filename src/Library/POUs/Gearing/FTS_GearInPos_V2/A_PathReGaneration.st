// PATH: _root/Device/Plc Logic/Application/Library/POUs/Gearing/FTS_GearInPos_V2/A_PathReGaneration
// === IMPLEMENTATION ===

IF stSlaveAxis.stAxisStatus.bPositiveDirection THEN
	IF (stSlaveAxis.stAxisStatus.pPremover=0)THEN 
		_pPremover:=ADR(_stAxisNo);
	ELSE
		_pPremover:=stSlaveAxis.stAxisStatus.pPremover;
	END_IF
ELSE
	IF (stSlaveAxis.stAxisStatus.pAftermover=0)THEN 
		_pPremover:=ADR(_stAxisNo);
	ELSE
		_pPremover:=stSlaveAxis.stAxisStatus.pAftermover;
	END_IF
END_IF

stSlaveAxis.stAxisStatus.stPathRef.fGap:=_fGap;


stSlaveAxis.stPLCTONC.stStartPosition.fPosition:=stSlaveAxis.stNcTOPLC.fActPos;
stSlaveAxis.stPLCTONC.stStartPosition.fVelocity:=stSlaveAxis.stNcTOPLC.fActVelo;
stSlaveAxis.stPLCTONC.stStartPosition.fAccleration:=_fAcc;
stSlaveAxis.stPLCTONC.stStartPosition.fDeceleration:=_fDec;
stSlaveAxis.stPLCTONC.stStartPosition.fbJerk:=fJerk;


(******************save premover path ***************)
IF (_pPremover^.stNcTOPLC.nAxisId<>0)AND NOT bCollsionNotValid THEN
	
	(**************find target position***********)
	IF stSlaveAxis.stAxisStatus.bPositiveDirection THEN
		_fPrePosition:=FC_FindPosition(pPathData:=_pPremover^.stAxisStatus.stPathRef.aSafePath )-_fClampLength;
		IF (_pPremover^.stNcTOPLC.fActPos<stSlaveAxis.stNcTOPLC.fActPos)THEN    //cycle positive move
			_fPrePosition:=_fPrePosition+stSlaveAxis.stNcTOPLC.fModuloFactor;
		    
		END_IF 
		_fPrePositionTemp:=_fPrePosition;
    ELSE
		_fPrePosition:=FC_FindPosition(pPathData:=_pPremover^.stAxisStatus.stPathRef.aSafePath )+_fClampLength;
		IF (_pPremover^.stNcTOPLC.fActPos>stSlaveAxis.stNcTOPLC.fActPos)THEN    //cycle negative  move
			_fPrePosition:=_fPrePosition-stSlaveAxis.stNcTOPLC.fModuloFactor;
		     
		END_IF
	    _fPrePositionTemp:=_fPrePosition;
	END_IF
    
	IF (_pPremover^.stAxisStatus.nNcCycleCounter=0)THEN      //premover is not ready
	
		IF stSlaveAxis.stAxisStatus.bPositiveDirection THEN
			IF (_pPremover^.stAxisStatus.stPathRef.fGap<>0)THEN
				_fPrePosition:=_pPremover^.stNcTOPLC.fActPos-_pPremover^.stAxisStatus.stPathRef.fGap-_fClampLength;
				IF (_pPremover^.stNcTOPLC.fActPos<stSlaveAxis.stNcTOPLC.fActPos)THEN 
					_fPrePosition:=_pPremover^.stNcTOPLC.fActPos+stSlaveAxis.stNcTOPLC.fModuloFactor-_pPremover^.stAxisStatus.stPathRef.fGap-_fClampLength;
				END_IF
				
			ELSE
				_fPrePosition:=_pPremover^.stNcTOPLC.fActPos-_pPremover^.stAxisParam.fGap-_pPremover^.stAxisParam.fClampLength*0.5-_fClampLength;
				IF (_pPremover^.stNcTOPLC.fActPos<stSlaveAxis.stNcTOPLC.fActPos)THEN 
					_fPrePosition:=_pPremover^.stNcTOPLC.fActPos+stSlaveAxis.stNcTOPLC.fModuloFactor-_pPremover^.stAxisParam.fGap-_pPremover^.stAxisParam.fClampLength*0.5-_fClampLength;
				END_IF
			    
			END_IF
			IF (_fPrePosition<=stSlaveAxis.stNcTOPLC.fActPos)THEN 
			    _bSegOver:=TRUE;
                RETURN; 
		    END_IF
		ELSE
			IF (_pPremover^.stAxisStatus.stPathRef.fGap<>0)THEN
				_fPrePosition:=_pPremover^.stNcTOPLC.fActPos+_pPremover^.stAxisStatus.stPathRef.fGap+_fClampLength; 
				IF (_pPremover^.stNcTOPLC.fActPos>stSlaveAxis.stNcTOPLC.fActPos)THEN    //cycle negative  move
					_fPrePosition:=_pPremover^.stNcTOPLC.fActPos-stSlaveAxis.stNcTOPLC.fModuloFactor+_pPremover^.stAxisStatus.stPathRef.fGap+_fClampLength; 
				END_IF
		    ELSE
				_fPrePosition:=_pPremover^.stNcTOPLC.fActPos+_pPremover^.stAxisParam.fGap+_pPremover^.stAxisParam.fClampLength*0.5+_fClampLength; 
				IF (_pPremover^.stNcTOPLC.fActPos>stSlaveAxis.stNcTOPLC.fActPos)THEN    //cycle negative  move
					_fPrePosition:=_pPremover^.stNcTOPLC.fActPos-stSlaveAxis.stNcTOPLC.fModuloFactor+_pPremover^.stAxisParam.fGap+_pPremover^.stAxisParam.fClampLength*0.5+_fClampLength; 
				END_IF
			
			END_IF
			IF (_fPrePosition>=stSlaveAxis.stNcTOPLC.fActPos)THEN 
			    _bSegOver:=TRUE;
                RETURN; 
		    END_IF
			
		END_IF
	END_IF
	
	IF stSlaveAxis.stAxisStatus.bPositiveDirection THEN
		IF (_fSetPos<=_fPrePosition)THEN
			stSlaveAxis.stPLCTONC.stEndPosition.fPosition:=_fSetPos;
		ELSE
			stSlaveAxis.stPLCTONC.stEndPosition.fPosition:=_fPrePosition;
		END_IF
	ELSE
		IF(_fSetPos>_fPrePosition)THEN
			stSlaveAxis.stPLCTONC.stEndPosition.fPosition:=_fSetPos;
		ELSE
			stSlaveAxis.stPLCTONC.stEndPosition.fPosition:=_fPrePosition;
		END_IF
	END_IF
	stSlaveAxis.stPLCTONC.fTargetVelocity:=_fSetVelo;
    stSlaveAxis.stPLCTONC.stEndPosition.fAccleration:=_fAcc;
    stSlaveAxis.stPLCTONC.stEndPosition.fDeceleration:=_fDec;
    stSlaveAxis.stPLCTONC.stEndPosition.fbJerk:=fJerk;
	IF stSlaveAxis.stAxisStatus.bPositiveDirection THEN
	    _fDistance:=stSlaveAxis.stPLCTONC.stEndPosition.fPosition-stSlaveAxis.stPLCTONC.stStartPosition.fPosition;
	ELSE
		_fDistance:=ABS(stSlaveAxis.stPLCTONC.stEndPosition.fPosition-stSlaveAxis.stPLCTONC.stStartPosition.fPosition);
	END_IF
	
	IF (_fDistance<=10) THEN
         _bSegOver:=TRUE; 
		RETURN ;
	END_IF
	
ELSE
	
	stSlaveAxis.stPLCTONC.stEndPosition.fPosition:=_fSetPos+stSlaveAxis.stNcTOPLC.nModuloSetTurns*stSlaveAxis.stNcTOPLC.fModuloFactor;;
    stSlaveAxis.stPLCTONC.stEndPosition.fVelocity:=0;
    stSlaveAxis.stPLCTONC.stEndPosition.fAccleration:=fAcceleration;
    stSlaveAxis.stPLCTONC.stEndPosition.fDeceleration:=fDeceleration;
    stSlaveAxis.stPLCTONC.stEndPosition.fbJerk:=fJerk;
	stSlaveAxis.stPLCTONC.fTargetVelocity:=_fSetVelo;
	IF stSlaveAxis.stAxisStatus.bPositiveDirection THEN
	    _fDistance:=stSlaveAxis.stPLCTONC.stEndPosition.fPosition-stSlaveAxis.stPLCTONC.stStartPosition.fPosition;
	ELSE
		_fDistance:=ABS(stSlaveAxis.stPLCTONC.stEndPosition.fPosition-stSlaveAxis.stPLCTONC.stStartPosition.fPosition);
	END_IF
	
	IF (_fDistance<=10) THEN 
		 _bSegOver:=TRUE;
		RETURN ;
	END_IF
END_IF 


