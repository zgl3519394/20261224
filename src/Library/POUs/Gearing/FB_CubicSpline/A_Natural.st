// PATH: _root/Device/Plc Logic/Application/Library/POUs/Gearing/FB_CubicSpline/A_Natural
// === IMPLEMENTATION ===
FOR _nIndex:=0 TO (nSize-3)  DO 
	_faMatrix_A[_nIndex]:=_faH[_nIndex];
	_faMatrix_B[_nIndex]:=2*(_faH[_nIndex]+_faH[_nIndex+1]);
	_faMatrix_C[_nIndex+1]:=_faH[_nIndex+1];
	
END_FOR
