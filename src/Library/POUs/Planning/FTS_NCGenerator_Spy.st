// PATH: _root/Device/Plc Logic/Application/Library/POUs/Planning/FTS_NCGenerator_Spy
// === DECLARATION ===
FUNCTION_BLOCK FTS_NCGenerator_Spy
VAR_IN_OUT
	stAxis: ST_Axis;
END_VAR
VAR_INPUT
	fCycleTime: LREAL;
END_VAR
VAR
	///_bCalStart             :BOOL:=FALSE;
	_bEnable: BOOL;
	///_bAutoPlan             :BOOL:=FALSE;
	_bCalculateDone: BOOL;
	_nIndex: UINT;
	_fLinearDealt: LREAL;
	_fLastPos: LREAL;
END_VAR
VAR CONSTANT
	cStateIdle: INT := 0;
	cStateReady: INT := 1;
	cStatePathGenerator: INT := 2;
	cDealtGap: REAL := 10000;
	cNcCycle: REAL := 0.001;
	cPointBuffer: UINT := 10;
END_VAR

// === IMPLEMENTATION ===
// control logic 

IF stAxis.stPLCTONC.bNcEnable  THEN
 
   A_GetPosition();
ELSE
	stAxis.stAxisStatus.nNcCycleCounter:=0;
END_IF

