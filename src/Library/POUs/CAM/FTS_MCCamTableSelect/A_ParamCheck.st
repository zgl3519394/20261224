// PATH: _root/Device/Plc Logic/Application/Library/POUs/CAM/FTS_MCCamTableSelect/A_ParamCheck
// === IMPLEMENTATION ===
//参数校验

IF (ADR(stMasterAxis)=0)THEN 
	_bParamError:=TRUE;  
	nErrorID:=30414;
    RETURN;	
END_IF
IF ADR(stMasterAxis)=ADR(stSlaveAxis)THEN
	_bParamError:=TRUE;  
     nErrorID :=30415;	    
END_IF

IF (nCamTableID<>stCamTable.nCamTableID)THEN
	_bParamError:=TRUE;
	nErrorID :=30416;
END_IF
