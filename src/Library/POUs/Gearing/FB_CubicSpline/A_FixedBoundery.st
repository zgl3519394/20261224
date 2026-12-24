// PATH: _root/Device/Plc Logic/Application/Library/POUs/Gearing/FB_CubicSpline/A_FixedBoundery
// === IMPLEMENTATION ===
// 计算A,B,C,D矩阵
FOR _nIndex:=0 TO (nSize-3)  DO 
	_faMatrix_A[_nIndex]:=_faH[_nIndex];
	_faMatrix_B[_nIndex]:=2*(_faH[_nIndex]+_faH[_nIndex+1]);
	_faMatrix_C[_nIndex+1]:=_faH[_nIndex+1];
END_FOR

FOR _nIndex:=0 TO (nSize-3)  DO 
	
	_faMatrix_D[_nIndex]:= 6*((faY[nSize+_nIndex+2]-faY[nSize+_nIndex+1])/_faH[_nIndex+1]-(faY[nSize+_nIndex+1]-faY[nSize+_nIndex])/_faH[_nIndex]);
	
END_FOR

//计算M矩阵
(*_fTDMA(
			nDimension:=nSize-3 , 
			faMatrix_A:=_faMatrix_A, 
			faMatrix_B:=_faMatrix_B , 
			faMatrix_C:=_faMatrix_C, 
			faMatrix_D:=_faMatrix_D , 
			faMatrix_X=>_faMatrix_E );*)
					
// 修正M矩阵M0,Mn


