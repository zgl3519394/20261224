// PATH: _root/Device/Plc Logic/Application/Library/POUs/Gearing/FB_CubicSpline
// === DECLARATION ===
FUNCTION_BLOCK FB_CubicSpline
VAR_INPUT
	nSize: INT;
	eSplineType: E_SplineType;
	faX: ARRAY[0..5] OF LREAL;
	faY: ARRAY[0..5] OF LREAL;
END_VAR
VAR
	_nIndex: INT;
	_faH: ARRAY[0..5] OF LREAL;
	_faMatrix_A: ARRAY[0..(cArraySize - 1)] OF LREAL;
	_faMatrix_B: ARRAY[0..(cArraySize - 1)] OF LREAL;
	_faMatrix_C: ARRAY[0..(cArraySize - 1)] OF LREAL;
	_faMatrix_D: ARRAY[0..(cArraySize - 1)] OF LREAL;
	_faMatrix_ai: ARRAY[0..(cArraySize - 1)] OF LREAL;
	_faMatrix_bi: ARRAY[0..(cArraySize - 1)] OF LREAL;
	_faMatrix_ci: ARRAY[0..(cArraySize - 1)] OF LREAL;
	_faMatrix_di: ARRAY[0..(cArraySize - 1)] OF LREAL;
	_faMatrix_E: ARRAY[0..(cArraySize - 1)] OF LREAL;
	_fTDMA: FB_TDMA;
END_VAR
VAR CONSTANT
	cArraySize: INT := 5;
END_VAR

// === IMPLEMENTATION ===


//计算步长即数据点区间
FOR _nIndex:=0 TO (nSize-1)  DO 
	_faH[_nIndex]:=faX[_nIndex+1]-faX[_nIndex+1];
END_FOR



IF (eSplineType=E_SplineType.SPLINE_NATURAL) THEN        //自然边界
	A_Natural();
	
ELSIF (eSplineType=E_SplineType.SPLINE_FIXEDBOUNDARY) THEN    //固定边界
	A_FixedBoundery();
		
ELSIF (eSplineType=E_SplineType.SPLINE_NONODEBOUNDARY) THEN    //固定边界			
    A_NoNodeBoundery();	
	
ELSE    //非节点边界
   A_Natural();
	
END_IF
