// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Standard/FTS_MCJog_Std/A_CalcutaPath
// === IMPLEMENTATION ===
stAxis.stPLCTONC.stStartPosition.fPosition:=stAxis.stNcTOPLC.fActPos;
stAxis.stPLCTONC.stStartPosition.fVelocity:=stAxis.stNcTOPLC.fActVelo;
stAxis.stPLCTONC.stStartPosition.fAccleration:=_fAcc;
stAxis.stPLCTONC.stStartPosition.fDeceleration:=_fDec;
stAxis.stPLCTONC.stStartPosition.fbJerk:=fJerk;

stAxis.stPLCTONC.fTargetVelocity:=_fSetVelo;
stAxis.stPLCTONC.stEndPosition.fVelocity:=0;
stAxis.stPLCTONC.stEndPosition.fAccleration:=_fAcc;
stAxis.stPLCTONC.stEndPosition.fDeceleration:=_fDec;
stAxis.stPLCTONC.stEndPosition.fbJerk:=fJerk;

IF(_eCommand=E_Command.COMMAND_JOGFORWARD)THEN 
         stAxis.stPLCTONC.stEndPosition.fPosition:=stAxis.stPLCTONC.stStartPosition.fPosition+fPositivePosSet;
         _fDistance:=stAxis.stPLCTONC.stEndPosition.fPosition-stAxis.stPLCTONC.stStartPosition.fPosition;
		 IF (_fDistance<=10)THEN 
			  _bSegDone:=TRUE;
			 RETURN ;
		 END_IF
ELSE
  IF(_eCommand=E_Command.COMMAND_JOGBACKWARD)THEN 
         stAxis.stPLCTONC.stEndPosition.fPosition:=stAxis.stPLCTONC.stStartPosition.fPosition+fNegativePosSet;
         _fDistance:=ABS(stAxis.stPLCTONC.stEndPosition.fPosition-stAxis.stPLCTONC.stStartPosition.fPosition);
		 IF (_fDistance<=10)THEN 
			 _bSegDone:=TRUE;
			 RETURN ;
		 END_IF
    END_IF
   
END_IF 

IF(_eCommand=E_Command.COMMAND_JOGFORWARD)THEN 
    stAxis.stAxisStatus.bPositiveDirection:=TRUE;
    stAxis.stAxisStatus.bNegativeDirection:=FALSE;
ELSIF(_eCommand=E_Command.COMMAND_JOGBACKWARD)THEN 
    stAxis.stAxisStatus.bPositiveDirection:=FALSE;
    stAxis.stAxisStatus.bNegativeDirection:=TRUE;
ELSE
	stAxis.stAxisStatus.bPositiveDirection:=TRUE;
    stAxis.stAxisStatus.bNegativeDirection:=FALSE;
END_IF 
_bPathCalDone:=TRUE;

