// PATH: _root/Device/Plc Logic/Application/Library/POUs/Function/FC_FindPosition
// === DECLARATION ===
FUNCTION FC_FindPosition : LREAL
VAR_INPUT
	///05/05
	pPathData: ARRAY[0..2] OF ST_PathSegment;
END_VAR
VAR
	_nIndex: UINT;
	_nSize: UINT;
	_fPostion: LREAL;
END_VAR

// === IMPLEMENTATION ===

FOR _nIndex:=0 TO  2  DO
	IF (pPathData[_nIndex].fTotalTime=0)AND(_nIndex>0)THEN 
		_fPostion:=pPathData[_nIndex-1].fEndPos;
	    EXIT;
	END_IF

END_FOR
FC_FindPosition:=_fPostion;
