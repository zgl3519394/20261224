// PATH: _root/Device/Plc Logic/Application/Library/POUs/CAM/FTS_MCReadCam/A_ParamCheck
// === IMPLEMENTATION ===
//参数校验
IF (nMasterID>(GVL_MC.cMasterNum+1)) OR (nMasterID<=0) THEN
	_bParamError:=TRUE;
    nErrorId:=30404;
	RETURN ;
END_IF

IF (nCamTableID>(GVL_MC.cCAMTableNum+1))OR (nCamTableID<=0)THEN
	_bParamError:=TRUE;
	 nErrorId:=30405;
	 return;
END_IF


