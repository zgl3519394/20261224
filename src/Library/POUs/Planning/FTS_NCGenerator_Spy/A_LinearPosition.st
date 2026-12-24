// PATH: _root/Device/Plc Logic/Application/Library/POUs/Planning/FTS_NCGenerator_Spy/A_LinearPosition
// === IMPLEMENTATION ===


stAxis.stAxisStatus.nNcCycleCounter:=stAxis.stAxisStatus.nNcCycleCounter+1;
IF (_fLastPos<>stAxis.stPLCTONC.stEndPosition.fPosition) THEN 
	IF (stAxis.stPLCTONC.nLinearPointNum<>0)THEN
        _fLinearDealt:=(stAxis.stPLCTONC.stEndPosition.fPosition-stAxis.stNcTOPLC.fActPos)/stAxis.stPLCTONC.nLinearPointNum;
	ELSE
		_fLinearDealt:=(stAxis.stPLCTONC.stEndPosition.fPosition-stAxis.stNcTOPLC.fActPos)/10;
	END_IF
END_IF 

	
stAxis.stNcTOPLC.fActPos:=stAxis.stNcTOPLC.fActPos+_fLinearDealt;	
stAxis.stNcTOPLC.fSetPos:=stAxis.stNcTOPLC.fActPos;


stAxis.stNcTOPLC.fSetVelo:=_fLinearDealt/0.001;
stAxis.stNcTOPLC.fActVelo:=_fLinearDealt/0.001;

IF (stAxis.stNcTOPLC.fActPos>=stAxis.stPLCTONC.stEndPosition.fPosition)THEN
	_fLinearDealt:=0;
END_IF

_fLastPos:=stAxis.stPLCTONC.stEndPosition.fPosition;
