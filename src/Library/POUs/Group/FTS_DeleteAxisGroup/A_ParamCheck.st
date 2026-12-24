// PATH: _root/Device/Plc Logic/Application/Library/POUs/Group/FTS_DeleteAxisGroup/A_ParamCheck
// === IMPLEMENTATION ===
IF (stAxis.stNcTOPLC.nAxisId=0)THEN
	_bParamError:=TRUE;
    nErrorID:=30806;
    RETURN;
END_IF

IF (nGroupId<=0)OR (nGroupId>GVL_MC.cGroupNum)  THEN
	_bParamError:=TRUE;
    nErrorID:=30807;
    RETURN;
END_IF



