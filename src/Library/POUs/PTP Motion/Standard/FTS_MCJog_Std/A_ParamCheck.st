// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Standard/FTS_MCJog_Std/A_ParamCheck
// === IMPLEMENTATION ===
 IF (fVelocity=0) THEN       // param error 
		  _nStep:=100;
		  bError:=TRUE;
		  nErrorID:=30388;
		  
END_IF
