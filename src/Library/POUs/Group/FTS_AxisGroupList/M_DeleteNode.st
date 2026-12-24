// PATH: _root/Device/Plc Logic/Application/Library/POUs/Group/FTS_AxisGroupList/M_DeleteNode
// === DECLARATION ===
METHOD M_DeleteNode : BOOL
VAR_IN_OUT
	aRoadRef: ARRAY[1..GVl_MC.cRoadNum] OF ST_RoadRef;
END_VAR
VAR_INPUT
	nSysType: UINT;
	nRoadId: UINT;
	pAixs: POINTER TO ST_Axis := 0;
END_VAR
VAR
	_nIndex: UINT;
	_nSubIndex: UINT;
	_nMoverCounter: UINT;
	_nPos:  UINT;   //07.03   1 road没动子   2 road 头  3 road尾 4 中间
	_stNode: ST_Node;
	_stNode_No: ST_Node;
	_sMessage: STRING;
	_sMessage1: STRING;
END_VAR

// === IMPLEMENTATION ===
M_DeleteNode:=FALSE;
IF (nRoadId<=0)OR (nRoadId>GVl_MC.cRoadNum)THEN 
	RETURN;
END_IF

(*IF (nRoadId<>pAixs^.stNcTOPLC.nCuRoadID)THEN   //07.01
	RETURN;
END_IF*)  //07.11

IF (aRoadRef[nRoadId].nMoverCounter=0)THEN 
	RETURN;
END_IF
// 07.03
_nPos:=0;
_sMessage1:='';
_sMessage:='';
_nMoverCounter:=aRoadRef[nRoadId].nMoverCounter;

FOR _nIndex:=1 TO _nMoverCounter  DO
	IF (aRoadRef[nRoadId].aNode[_nIndex].nAxisId=pAixs^.stNcTOPLC.nAxisId)THEN 
		_stNode.pPremover:=aRoadRef[nRoadId].aNode[_nIndex].pPremover;
		_stNode.pAftermover:=aRoadRef[nRoadId].aNode[_nIndex].pAftermover;
		_stNode.pMover:=aRoadRef[nRoadId].aNode[_nIndex].pMover;
		
		FOR _nSubIndex:=_nIndex TO (_nMoverCounter-1)  DO
			
			 aRoadRef[nRoadId].aNode[_nSubIndex]:=aRoadRef[nRoadId].aNode[_nSubIndex+1];
		END_FOR
		aRoadRef[nRoadId].aNode[_nMoverCounter]:=_stNode_No;
		IF (_nIndex=1)THEN
		   aRoadRef[nRoadId].pLastAixs:=_stNode.pPremover;
		   
		   IF (nSysType=3)THEN
			   IF (_nMoverCounter=1)THEN 
                  aRoadRef[nRoadId].pFirstAixs:=0;
               ELSIF (_nMoverCounter=2)THEN  
				   aRoadRef[nRoadId].aNode[_nIndex].pAftermover:=0;
				   aRoadRef[nRoadId].aNode[_nIndex].pPremover:=0;
				   // 增加前置后置同步更新  07.11
				   aRoadRef[nRoadId].aNode[_nIndex].pMover^.stAxisStatus.pAftermover:=aRoadRef[nRoadId].aNode[_nIndex].pAftermover;
				   aRoadRef[nRoadId].aNode[_nIndex].pMover^.stAxisStatus.pPremover:=aRoadRef[nRoadId].aNode[_nIndex].pPremover;
               ELSE 
			      aRoadRef[nRoadId].aNode[_nIndex].pAftermover:=_stNode.pAftermover;
			      aRoadRef[nRoadId].aNode[_nMoverCounter-1].pPremover:=_stNode.pPremover;
				  
				  // 增加前置后置同步更新  07.11
				  aRoadRef[nRoadId].aNode[_nIndex].pMover^.stAxisStatus.pAftermover:=aRoadRef[nRoadId].aNode[_nIndex].pAftermover;
				  aRoadRef[nRoadId].aNode[_nMoverCounter-1].pMover^.stAxisStatus.pPremover:=aRoadRef[nRoadId].aNode[_nMoverCounter-1].pPremover;
			   END_IF
		   ELSE
			   aRoadRef[nRoadId].aNode[_nIndex].pAftermover:=0;
			   IF (_nMoverCounter=1)THEN 
				   aRoadRef[nRoadId].pFirstAixs:=0;
			   ELSE
					aRoadRef[nRoadId].aNode[1].pMover^.stAxisStatus.pAftermover:=0;
					// 增加同步更新
					aRoadRef[nRoadId].aNode[1].pMover^.stAxisStatus.pAftermover:=aRoadRef[nRoadId].aNode[_nIndex].pAftermover;   //02.03
			   END_IF
		   
		   END_IF
		ELSE
		   aRoadRef[nRoadId].aNode[_nIndex-1].pPremover:=_stNode.pPremover;
		   aRoadRef[nRoadId].aNode[_nIndex].pAftermover:=_stNode.pAftermover;
		   IF (_nIndex=_nMoverCounter)THEN 
			    aRoadRef[nRoadId].pFirstAixs:=_stNode.pAftermover;
				aRoadRef[nRoadId].aNode[_nMoverCounter]:=_stNode_No;
				IF (nSysType=3)THEN
					// 增加前置后置同步更新  07.11
				   aRoadRef[nRoadId].aNode[_nIndex-1].pPremover:=aRoadRef[nRoadId].aNode[1].pMover;  //07.02
			       aRoadRef[nRoadId].aNode[1].pAftermover:= aRoadRef[nRoadId].aNode[_nIndex-1].pMover;
				   
				   aRoadRef[nRoadId].aNode[1].pMover^.stAxisStatus.pAftermover:=aRoadRef[nRoadId].aNode[1].pAftermover;
				   aRoadRef[nRoadId].aNode[_nIndex-1].pMover^.stAxisStatus.pPremover:=aRoadRef[nRoadId].aNode[_nIndex-1].pPremover;
				ELSE
					// 增加前置后置同步更新  07.11
				    aRoadRef[nRoadId].aNode[_nIndex-1].pMover^.stAxisStatus.pPremover:=aRoadRef[nRoadId].aNode[_nIndex-1].pPremover;
				END_IF

		   ELSE
			   // 增加前置后置同步更新  07.11
			   aRoadRef[nRoadId].aNode[_nIndex-1].pMover^.stAxisStatus.pPremover:=aRoadRef[nRoadId].aNode[_nIndex-1].pPremover;
			   aRoadRef[nRoadId].aNode[_nIndex].pMover^.stAxisStatus.pAftermover:=aRoadRef[nRoadId].aNode[_nIndex].pAftermover;
			   
		   END_IF
		END_IF
		aRoadRef[nRoadId].nMoverCounter:=aRoadRef[nRoadId].nMoverCounter-1;
	    EXIT;
	END_IF   
END_FOR
M_DeleteNode:=TRUE;

// 07.03 增加日志
IF GVL_MC.cDebug  THEN
	    
		  _sMessage:=CONCAT(DWORD_TO_STRING(pAixs^.stNcTOPLC.nAxisId),',delete');
		  _sMessage:=CONCAT(_sMessage,',');
		  _sMessage:=CONCAT(_sMessage,LREAL_TO_STRING(pAixs^.stNcTOPLC.fActPos));
		  _sMessage:=CONCAT(_sMessage,',');
		  _sMessage:=CONCAT(_sMessage,UINT_TO_STRING(_nMoverCounter));
          _sMessage:=CONCAT(_sMessage,',');	 
		  _sMessage:=CONCAT(_sMessage,UINT_TO_STRING(aRoadRef[nRoadId].nMoverCounter));
   	      _sMessage:=CONCAT(_sMessage,',');
		  _sMessage:=CONCAT(_sMessage,UINT_TO_STRING(_nPos));
		  _sMessage:=CONCAT(_sMessage,',');
		  _sMessage:=CONCAT(_sMessage,UINT_TO_STRING(nRoadId));
		  ADSLOGSTR(ADSLOG_MSGTYPE_HINT, _sMessage, '');
END_IF

(*M_DeleteNode:=FALSE;
IF (nRoadId<=0)OR (nRoadId>GVl_MC.cRoadNum)THEN 
	RETURN;
END_IF

(*IF (nRoadId<>pAixs^.stNcTOPLC.nCuRoadID)THEN   //07.01
	RETURN;
END_IF*)  //07.11

IF (aRoadRef[nRoadId].nMoverCounter=0)THEN 
	RETURN;
END_IF

_nMoverCounter:=aRoadRef[nRoadId].nMoverCounter;

FOR _nIndex:=1 TO _nMoverCounter  DO
	IF (aRoadRef[nRoadId].aNode[_nIndex].nAxisId=pAixs^.stNcTOPLC.nAxisId)THEN 
		// 保存要删除的节点
		_stNode.pPremover:=aRoadRef[nRoadId].aNode[_nIndex].pPremover;
		_stNode.pAftermover:=aRoadRef[nRoadId].aNode[_nIndex].pAftermover;
		_stNode.pMover:=aRoadRef[nRoadId].aNode[_nIndex].pMover;
	
		(*FOR _nSubIndex:=_nIndex TO _nMoverCounter  DO
			 aRoadRef[nRoadId].aNode[_nSubIndex]:=aRoadRef[nRoadId].aNode[_nSubIndex+1];
		END_FOR*)  //06.22
		// 后续节点往前移动
		Memset(ADR(aRoadRef[nRoadId].aNode[_nIndex]),0,SIZEOF(aRoadRef[nRoadId].aNode[_nIndex]));
		Memmove(ADR(aRoadRef[nRoadId].aNode[_nIndex]),ADR(aRoadRef[nRoadId].aNode[_nIndex+1]),(_nMoverCounter-_nIndex+1)*SIZEOF(aRoadRef[nRoadId].aNode[_nIndex]));
			
		IF (_nIndex=1)THEN
		   aRoadRef[nRoadId].pLastAixs:=_stNode.pPremover;
		   IF (nSysType=3)THEN
			   IF (_nMoverCounter=1)THEN 
                  aRoadRef[nRoadId].pFirstAixs:=0;
				
               ELSIF (_nMoverCounter=2)THEN  
				   aRoadRef[nRoadId].aNode[_nIndex].pAftermover:=0;
				   aRoadRef[nRoadId].aNode[_nIndex].pPremover:=0;
				   // 增加前置后置同步更新  07.11
				   aRoadRef[nRoadId].aNode[_nIndex].pMover^.stAxisStatus.pAftermover:=aRoadRef[nRoadId].aNode[_nIndex].pAftermover;
				   aRoadRef[nRoadId].aNode[_nIndex].pMover^.stAxisStatus.pPremover:=aRoadRef[nRoadId].aNode[_nIndex].pPremover;
               ELSE 
			      aRoadRef[nRoadId].aNode[_nIndex].pAftermover:=_stNode.pAftermover;
			      aRoadRef[nRoadId].aNode[_nMoverCounter-1].pPremover:=_stNode.pPremover;
				  
				  // 增加前置后置同步更新  07.11
				  aRoadRef[nRoadId].aNode[_nIndex].pMover^.stAxisStatus.pAftermover:=aRoadRef[nRoadId].aNode[_nIndex].pAftermover;
				  aRoadRef[nRoadId].aNode[_nMoverCounter-1].pMover^.stAxisStatus.pPremover:=aRoadRef[nRoadId].aNode[_nMoverCounter-1].pPremover;
			   END_IF
		   ELSE
			   aRoadRef[nRoadId].aNode[_nIndex].pAftermover:=0;
			   IF (_nMoverCounter=1)THEN 
				   aRoadRef[nRoadId].pFirstAixs:=0;
			   ELSE
					aRoadRef[nRoadId].aNode[1].pMover^.stAxisStatus.pAftermover:=0;
					// 增加同步更新
					aRoadRef[nRoadId].aNode[1].pMover^.stAxisStatus.pAftermover:=aRoadRef[nRoadId].aNode[_nIndex].pAftermover;   //02.03
			   END_IF
		   END_IF
		ELSE
		   aRoadRef[nRoadId].aNode[_nIndex-1].pPremover:=_stNode.pPremover;
		   aRoadRef[nRoadId].aNode[_nIndex].pAftermover:=_stNode.pAftermover;
		   IF (_nIndex=_nMoverCounter)THEN 
			    aRoadRef[nRoadId].pFirstAixs:=_stNode.pAftermover;
				//aRoadRef[nRoadId].aNode[_nMoverCounter]:=_stNode_No;  // 06.23
				Memset(ADR(aRoadRef[nRoadId].aNode[_nIndex]),0,SIZEOF(aRoadRef[nRoadId].aNode[_nIndex]));  //06.23
				
				IF (nSysType=3)THEN
					// 增加前置后置同步更新  07.11
				   aRoadRef[nRoadId].aNode[_nIndex-1].pPremover:=aRoadRef[nRoadId].aNode[1].pMover;  //07.02
			       aRoadRef[nRoadId].aNode[1].pAftermover:= aRoadRef[nRoadId].aNode[_nIndex-1].pMover;
				   
				   aRoadRef[nRoadId].aNode[1].pMover^.stAxisStatus.pAftermover:=aRoadRef[nRoadId].aNode[1].pAftermover;
				   aRoadRef[nRoadId].aNode[_nIndex-1].pMover^.stAxisStatus.pPremover:=aRoadRef[nRoadId].aNode[_nIndex-1].pPremover;
				ELSE
					// 增加前置后置同步更新  07.11
				   // aRoadRef[nRoadId].aNode[_nIndex-1].pMover^.stAxisStatus.pAftermover:=aRoadRef[nRoadId].aNode[_nIndex-1].pAftermover;
				    aRoadRef[nRoadId].aNode[_nIndex-1].pMover^.stAxisStatus.pPremover:=aRoadRef[nRoadId].aNode[_nIndex-1].pPremover;
					
				END_IF

		   ELSE
			   // 增加前置后置同步更新  07.11
			   aRoadRef[nRoadId].aNode[_nIndex-1].pMover^.stAxisStatus.pPremover:=aRoadRef[nRoadId].aNode[_nIndex-1].pPremover;
			   aRoadRef[nRoadId].aNode[_nIndex].pMover^.stAxisStatus.pAftermover:=aRoadRef[nRoadId].aNode[_nIndex].pAftermover;
			   
		   END_IF
		END_IF
		aRoadRef[nRoadId].nMoverCounter:=aRoadRef[nRoadId].nMoverCounter-1;
	    EXIT;
	END_IF   
END_FOR
M_DeleteNode:=true;*)


