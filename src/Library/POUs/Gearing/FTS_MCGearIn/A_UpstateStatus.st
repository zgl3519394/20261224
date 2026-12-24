// PATH: _root/Device/Plc Logic/Application/Library/POUs/Gearing/FTS_MCGearIn/A_UpstateStatus
// === IMPLEMENTATION ===

IF bInGear THEN 
	stSlaveAxis.stAxisStatus.nCycleCounter:=stMasterAxis.stAxisStatus.nCycleCounter;
    stSlaveAxis.stAxisStatus.nStep:=stMasterAxis.stAxisStatus.nStep;
	IF  NOT _bDeleteNodeOk THEN 
  
	   _bDeleteNodeOk:=_fbAxisGroupList.M_DeleteNode(aRoadRef:=GVL_MC.aRoadRef , nRoadId:=_nCuRoadID, nSysType:=_nSysType, pAixs:=ADR(stSlaveAxis) );
	   
    END_IF	
ELSE
	_bDeleteNodeOk:=FALSE;
END_IF


