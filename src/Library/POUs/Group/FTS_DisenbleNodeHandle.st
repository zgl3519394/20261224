// PATH: _root/Device/Plc Logic/Application/Library/POUs/Group/FTS_DisenbleNodeHandle
// === DECLARATION ===
{attribute 'no_assign'}
FUNCTION_BLOCK FTS_DisenbleNodeHandle
VAR_IN_OUT
	aRoadRef: ARRAY[1..GVl_MC.cRoadNum] OF ST_RoadRef;
	aAxis: ARRAY[1..GVL_MC.MAX_MOVER] OF ST_Axis;
END_VAR
VAR_INPUT
	nSysType: UINT;
END_VAR
VAR
	_nIndex: UINT;
	fbAxisGroupList: FTS_AxisGroupList;
END_VAR
VAR CONSTANT
	nRoadNum: UINT := 10;
	nMoverNum: UINT := 20;
END_VAR

// === IMPLEMENTATION ===
// 1,4  接驳  2 直线 3 环形
IF (nSysType=2)OR (nSysType=3)OR(nSysType=0)THEN 
	RETURN;
END_IF

FOR _nIndex:=1 TO GVL_MC.MAX_MOVER  DO
	IF (aAxis[_nIndex].stNcTOPLC.nAxisId<>0) AND  aAxis[_nIndex].stAxisStatus.bDisabled THEN 
	   IF (aAxis[_nIndex].stAxisStatus.nLastRoadID <> 0) THEN
		   IF (aAxis[_nIndex].stAxisStatus.nLastRoadID<>aAxis[_nIndex].stNcTOPLC.nCuRoadID)THEN 
				 fbAxisGroupList.M_InsertNode(aRoadRef:=aRoadRef , 
												nSysType:=aAxis[_nIndex].stAxisParam.stRoadParam.nSysType, 
												nRoadId:=aAxis[_nIndex].stNcTOPLC.nCuRoadID , 
												pAixs:=ADR(aAxis[_nIndex]));
												
				 fbAxisGroupList.M_DeleteNode(aRoadRef:=aRoadRef, 
												nSysType:=aAxis[_nIndex].stAxisParam.stRoadParam.nSysType, 
												nRoadId:=aAxis[_nIndex].stAxisStatus.nLastRoadID, 
												pAixs:=ADR(aAxis[_nIndex]));
				 aAxis[_nIndex].stAxisStatus.nLastRoadID:=aAxis[_nIndex].stNcTOPLC.nCuRoadID;
		   END_IF
	   END_IF 
	END_IF
END_FOR
