// PATH: _root/Device/Plc Logic/Application/Library/POUs/Filter/FB_FilterWindowV2
// === DECLARATION ===
FUNCTION_BLOCK FB_FilterWindowV2
VAR_INPUT
	nWindowSize: UINT;
	///nLength         :UDINT;
	fData: LREAL;
END_VAR
VAR_OUTPUT
	fOutputData: LREAL;
END_VAR
VAR
	_nIndex: UINT;
	_nJIndex: UINT;
	_nIIndex: UINT;
	_nNum: UDINT;
	_aRawData: ARRAY[0..nSetSize] OF LREAL;
	_aDataTemp: ARRAY[0..nSetSize] OF LREAL;
	_fSum: LREAL;
END_VAR
VAR CONSTANT
	nSetSize: UINT := 1000;
END_VAR

// === IMPLEMENTATION ===

IF (nWindowSize<>0)THEN
	
		_aRawData[_nNum]:=fData;
		_fSum:=0;
		FOR _nIIndex:=0 TO (nWindowSize-1)  DO 
			_fSum:=_aRawData[_nIIndex]+_fSum;
		END_FOR
		fOutputData:=_fSum/nWindowSize;
		
		IF (_nNum>=(nWindowSize-1))THEN 

		   FOR _nJIndex:=1 TO (nWindowSize-1)  DO 
			   _aRawData[_nJIndex-1]:=_aRawData[_nJIndex];
		   END_FOR 
		ELSE
		   _nNum:=_nNum+1;     
		   fOutputData:=_fSum/_nNum;
		END_IF
	
ELSE
	fOutputData:=fData;
END_IF
