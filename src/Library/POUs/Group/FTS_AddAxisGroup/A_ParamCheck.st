// PATH: _root/Device/Plc Logic/Application/Library/POUs/Group/FTS_AddAxisGroup/A_ParamCheck
// === IMPLEMENTATION ===
IF (stAxis.stNcTOPLC.nAxisId=0)THEN
	_bParamError:=TRUE;
    nErrorID:=30796;
    RETURN;
END_IF

IF (nGroupId<=0)OR (nGroupId>GVL_MC.cGroupNum)  THEN
	_bParamError:=TRUE;
    nErrorID:=30797;
    RETURN;
END_IF



IF (eGroupType=E_GroupType.GROUPTYPE_NONE) THEN
	_eGroupType:=E_GroupType.GROUPTYPE_ONEFORCE;
ELSE
	_eGroupType:=eGroupType;
END_IF
