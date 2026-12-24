// PATH: _root/Device/Plc Logic/Application/Library/POUs/Group/FTS_AxisGroupList/M_InsertNode
// === DECLARATION ===
METHOD M_InsertNode : BOOL
VAR_IN_OUT
	aRoadRef: ARRAY[1..GVl_MC.cRoadNum] OF ST_RoadRef;
END_VAR
VAR_INPUT
	nSysType: UINT;
	nRoadId: UINT;
	pAixs: POINTER TO ST_Axis := 0;
END_VAR
VAR
	_bFlag: BOOL;
	_nIndex: UINT;
	_nPos:  UINT;   //07.03   1 road没动子   2 road 头  3 road尾 4 中间
	_nAxisId:DWORD;
	_nSubIndex: UINT;
	_nMoverCounter: UINT;
	_stNode: ST_Node;
	_sMessage: STRING;
	_sMessage1: STRING;
END_VAR

// === IMPLEMENTATION ===
M_InsertNode:=FALSE;
IF (nRoadId<=0)OR (nRoadId>GVl_MC.cRoadNum)THEN 
	RETURN;
END_IF

IF (nRoadId<>pAixs^.stNcTOPLC.nCuRoadID)THEN 
	RETURN;
END_IF
_nMoverCounter:=aRoadRef[nRoadId].nMoverCounter;
// 07.03
_nPos:=0;
_nAxisId:=0; 
_sMessage1:='';
_sMessage:='';
// 06.16 增加前后置清除
(*pAixs^.stAxisStatus.pPremover:=0;
pAixs^.stAxisStatus.pAftermover:=0;
pAixs^.stAxisStatus.pNextRoadPremover:=0;*) //07.01 注释

//重现排序
IF (aRoadRef[nRoadId].nMoverCounter=0)THEN
	aRoadRef[nRoadId].aNode[1].nAxisId:=pAixs^.stNcTOPLC.nAxisId;
	aRoadRef[nRoadId].aNode[1].pAftermover:=0;
    aRoadRef[nRoadId].aNode[1].pPremover:=0;
    aRoadRef[nRoadId].aNode[1].pMover:=pAixs;
	aRoadRef[nRoadId].pFirstAixs:=pAixs;
	aRoadRef[nRoadId].pLastAixs:=pAixs;
	aRoadRef[nRoadId].nMoverCounter:=aRoadRef[nRoadId].nMoverCounter+1;
	pAixs^.stNcTOPLC.fModuloFactor:=aRoadRef[nRoadId].fLength;
	// 增加前置后置同步更新  07.11
	aRoadRef[nRoadId].aNode[1].pMover^.stAxisStatus.pPremover:=aRoadRef[nRoadId].aNode[1].pPremover;
	aRoadRef[nRoadId].aNode[1].pMover^.stAxisStatus.pAftermover:=aRoadRef[nRoadId].aNode[1].pAftermover;
	_nPos:=1;
ELSE
	IF (aRoadRef[nRoadId].aNode[_nMoverCounter].pMover=0) THEN
		RETURN;
	END_IF
	//IF (pAixs^.stNcTOPLC.fActPos<aRoadRef[nRoadId].aNode[1].pMover^.stNcTOPLC.fActPos)THEN    //尾部插入
	IF ((pAixs^.stNcTOPLC.fActPos<aRoadRef[nRoadId].aNode[1].pMover^.stNcTOPLC.fActPos) AND (pAixs^.stNcTOPLC.nCuRoadID=aRoadRef[nRoadId].aNode[1].pMover^.stNcTOPLC.nCuRoadID)) 
       OR((pAixs^.stNcTOPLC.fActPos<aRoadRef[nRoadId].aNode[1].pMover^.stNcTOPLC.fActPosLastRoad) AND (pAixs^.stNcTOPLC.nCuRoadID<>aRoadRef[nRoadId].aNode[1].pMover^.stNcTOPLC.nCuRoadID))THEN  //尾部插入节点	
		_bFlag:=FALSE;
		FOR _nIndex:=1 TO _nMoverCounter BY 1  DO
		   IF (aRoadRef[nRoadId].aNode[_nIndex].nAxisId=pAixs^.stNcTOPLC.nAxisId)THEN
			   _bFlag:=TRUE;
			    EXIT;
		   END_IF
		END_FOR
		IF _bFlag THEN 
			RETURN;
		END_IF
		// 07.01 复位前置和后置
		pAixs^.stAxisStatus.pPremover:=0;
        pAixs^.stAxisStatus.pAftermover:=0;
        pAixs^.stAxisStatus.pNextRoadPremover:=0;
		
		_nPos:=2;  //07.03
		_nAxisId:=aRoadRef[nRoadId].aNode[1].pMover^.stNcTOPLC.nAxisId;   // 07.03
		// 07.01 
		FOR _nIndex:=_nMoverCounter TO 1 BY -1  DO
		   aRoadRef[nRoadId].aNode[_nIndex+1]:=aRoadRef[nRoadId].aNode[_nIndex]; 
		END_FOR
		aRoadRef[nRoadId].aNode[1].nAxisId:=pAixs^.stNcTOPLC.nAxisId;
		aRoadRef[nRoadId].aNode[1].pAftermover:=0;
		aRoadRef[nRoadId].aNode[1].pPremover:=aRoadRef[nRoadId].pLastAixs;
		aRoadRef[nRoadId].aNode[1].pMover:=pAixs;
		aRoadRef[nRoadId].aNode[2].pAftermover:=pAixs;
		aRoadRef[nRoadId].pLastAixs:=pAixs;
		
		IF (nSysType=3)THEN
			IF _nMoverCounter>=2 THEN
			   aRoadRef[nRoadId].aNode[_nMoverCounter+1].pPremover:=pAixs;
			   aRoadRef[nRoadId].aNode[1].pAftermover:=aRoadRef[nRoadId].aNode[_nMoverCounter+1].pMover;  //07.02
			   // 增加前置后置同步更新  07.11
			    aRoadRef[nRoadId].aNode[_nMoverCounter+1].pMover^.stAxisStatus.pPremover:=aRoadRef[nRoadId].aNode[_nMoverCounter+1].pPremover;
				aRoadRef[nRoadId].aNode[1].pMover^.stAxisStatus.pAftermover:=aRoadRef[nRoadId].aNode[1].pAftermover;

			END_IF
		ELSE
				// 增加前置后置同步更新  07.11
			aRoadRef[nRoadId].aNode[1].pMover^.stAxisStatus.pPremover:=aRoadRef[nRoadId].aNode[1].pPremover;
			aRoadRef[nRoadId].aNode[1].pMover^.stAxisStatus.pAftermover:=aRoadRef[nRoadId].aNode[1].pAftermover;
			aRoadRef[nRoadId].aNode[2].pMover^.stAxisStatus.pAftermover:=aRoadRef[nRoadId].aNode[2].pAftermover;
		END_IF
		aRoadRef[nRoadId].nMoverCounter:=aRoadRef[nRoadId].nMoverCounter+1;
	
	//ELSIF(pAixs^.stNcTOPLC.fActPos>aRoadRef[nRoadId].aNode[_nMoverCounter].pMover^.stNcTOPLC.fActPos)THEN  // 头部插入
	ELSIF ((pAixs^.stNcTOPLC.fActPos>aRoadRef[nRoadId].aNode[_nMoverCounter].pMover^.stNcTOPLC.fActPos) AND (pAixs^.stNcTOPLC.nCuRoadID=aRoadRef[nRoadId].aNode[_nMoverCounter].pMover^.stNcTOPLC.nCuRoadID)) 
       OR((pAixs^.stNcTOPLC.fActPos>aRoadRef[nRoadId].aNode[_nMoverCounter].pMover^.stNcTOPLC.fActPosLastRoad) AND (pAixs^.stNcTOPLC.nCuRoadID<>aRoadRef[nRoadId].aNode[_nMoverCounter].pMover^.stNcTOPLC.nCuRoadID))THEN	
		_bFlag:=FALSE;
		FOR _nIndex:=1 TO _nMoverCounter BY 1  DO
		   IF (aRoadRef[nRoadId].aNode[_nIndex].nAxisId=pAixs^.stNcTOPLC.nAxisId)THEN
			   _bFlag:=TRUE;
			    EXIT;
		   END_IF
		END_FOR
		IF _bFlag THEN 
			RETURN;
		END_IF
		// 07.01 复位前置和后置
		pAixs^.stAxisStatus.pPremover:=0;
        pAixs^.stAxisStatus.pAftermover:=0;
        pAixs^.stAxisStatus.pNextRoadPremover:=0;
		
		_nPos:=3;  //07.03
		_nAxisId:=aRoadRef[nRoadId].aNode[_nMoverCounter].pMover^.stNcTOPLC.nAxisId;   // 07.03
		// 07.01 
		aRoadRef[nRoadId].aNode[_nMoverCounter+1].nAxisId:=pAixs^.stNcTOPLC.nAxisId;
		aRoadRef[nRoadId].aNode[_nMoverCounter+1].pAftermover:=aRoadRef[nRoadId].aNode[_nMoverCounter].pMover;
		aRoadRef[nRoadId].aNode[_nMoverCounter+1].pPremover:=0;
		aRoadRef[nRoadId].aNode[_nMoverCounter+1].pMover:=pAixs;
		aRoadRef[nRoadId].aNode[_nMoverCounter].pPremover:=pAixs;
		aRoadRef[nRoadId].pFirstAixs:=pAixs;
		aRoadRef[nRoadId].nMoverCounter:=aRoadRef[nRoadId].nMoverCounter+1;
		IF (nSysType=3)THEN
			
			aRoadRef[nRoadId].aNode[_nMoverCounter+1].pPremover:=aRoadRef[nRoadId].aNode[1].pMover;  //07.02
			aRoadRef[nRoadId].aNode[1].pAftermover:=pAixs;
			// 增加前置后置同步更新  07.11
			aRoadRef[nRoadId].aNode[_nMoverCounter+1].pMover^.stAxisStatus.pPremover:=aRoadRef[nRoadId].aNode[_nMoverCounter+1].pPremover;
			aRoadRef[nRoadId].aNode[_nMoverCounter+1].pMover^.stAxisStatus.pAftermover:=aRoadRef[nRoadId].aNode[_nMoverCounter+1].pAftermover;
			aRoadRef[nRoadId].aNode[1].pMover^.stAxisStatus.pAftermover:=aRoadRef[nRoadId].aNode[1].pAftermover;
		ELSE
			// 增加前置后置同步更新  07.11
			aRoadRef[nRoadId].aNode[_nMoverCounter+1].pMover^.stAxisStatus.pPremover:=aRoadRef[nRoadId].aNode[_nMoverCounter+1].pPremover;
			aRoadRef[nRoadId].aNode[_nMoverCounter+1].pMover^.stAxisStatus.pAftermover:=aRoadRef[nRoadId].aNode[_nMoverCounter+1].pAftermover;
			aRoadRef[nRoadId].aNode[_nMoverCounter].pMover^.stAxisStatus.pPremover:=aRoadRef[nRoadId].aNode[_nMoverCounter].pPremover;
		END_IF
		
	ELSE  //中间任意位置插入
		_bFlag:=FALSE;
		FOR _nIndex:=1 TO _nMoverCounter BY 1  DO
		   IF (aRoadRef[nRoadId].aNode[_nIndex].nAxisId=pAixs^.stNcTOPLC.nAxisId)THEN
			   _bFlag:=TRUE;
			    EXIT;
		   END_IF
		END_FOR
		IF _bFlag THEN 
			RETURN;
		END_IF
		// 07.01 复位前置和后置
		pAixs^.stAxisStatus.pPremover:=0;
        pAixs^.stAxisStatus.pAftermover:=0;
        pAixs^.stAxisStatus.pNextRoadPremover:=0;
		
		_nPos:=4;  //07.03
		//_nAxisId:=aRoadRef[nRoadId].aNode[_nMoverCounter].pMover^.stNcTOPLC.nAxisId;   // 07.03
		// 07.01 
		FOR _nIndex:=1 TO (_nMoverCounter-1)  DO
			_sMessage1:=CONCAT(_sMessage1,DWORD_TO_STRING(aRoadRef[nRoadId].aNode[_nIndex].pMover^.stNcTOPLC.nAxisId));  //07.03
			_sMessage1:=CONCAT(_sMessage1,',');  //07.03
			IF ((pAixs^.stNcTOPLC.nCuRoadID=aRoadRef[nRoadId].aNode[_nIndex].pMover^.stNcTOPLC.nCuRoadID)AND(pAixs^.stNcTOPLC.nCuRoadID=aRoadRef[nRoadId].aNode[_nIndex+1].pMover^.stNcTOPLC.nCuRoadID) AND
			    (pAixs^.stNcTOPLC.fActPos>aRoadRef[nRoadId].aNode[_nIndex].pMover^.stNcTOPLC.fActPos) AND (pAixs^.stNcTOPLC.fActPos<aRoadRef[nRoadId].aNode[_nIndex+1].pMover^.stNcTOPLC.fActPos))
                OR ((pAixs^.stNcTOPLC.nCuRoadID<>aRoadRef[nRoadId].aNode[_nIndex].pMover^.stNcTOPLC.nCuRoadID)AND(pAixs^.stNcTOPLC.nCuRoadID=aRoadRef[nRoadId].aNode[_nIndex+1].pMover^.stNcTOPLC.nCuRoadID) AND
			    (pAixs^.stNcTOPLC.fActPos>aRoadRef[nRoadId].aNode[_nIndex].pMover^.stNcTOPLC.fActPosLastRoad) AND (pAixs^.stNcTOPLC.fActPos<aRoadRef[nRoadId].aNode[_nIndex+1].pMover^.stNcTOPLC.fActPos))
				OR ((pAixs^.stNcTOPLC.nCuRoadID=aRoadRef[nRoadId].aNode[_nIndex].pMover^.stNcTOPLC.nCuRoadID)AND(pAixs^.stNcTOPLC.nCuRoadID<>aRoadRef[nRoadId].aNode[_nIndex+1].pMover^.stNcTOPLC.nCuRoadID) AND
			    (pAixs^.stNcTOPLC.fActPos>aRoadRef[nRoadId].aNode[_nIndex].pMover^.stNcTOPLC.fActPos) AND (pAixs^.stNcTOPLC.fActPos<aRoadRef[nRoadId].aNode[_nIndex+1].pMover^.stNcTOPLC.fActPosLastRoad)) THEN
			//IF (pAixs^.stNcTOPLC.fActPos>aRoadRef[nRoadId].aNode[_nIndex].pMover^.stNcTOPLC.fActPos) AND (pAixs^.stNcTOPLC.fActPos<aRoadRef[nRoadId].aNode[_nIndex+1].pMover^.stNcTOPLC.fActPos) THEN 
				 aRoadRef[nRoadId].nMoverCounter:=aRoadRef[nRoadId].nMoverCounter+1;
				_stNode.pMover:=aRoadRef[nRoadId].aNode[_nIndex+1].pMover;
				_nAxisId:=aRoadRef[nRoadId].aNode[_nIndex+1].pMover^.stNcTOPLC.nAxisId;   // 07.03
				 FOR _nSubIndex:=_nMoverCounter TO (_nIndex+1) BY -1  DO
					 aRoadRef[nRoadId].aNode[_nSubIndex+1]:=aRoadRef[nRoadId].aNode[_nSubIndex];
				 END_FOR
				 aRoadRef[nRoadId].aNode[_nIndex+1].nAxisId:=pAixs^.stNcTOPLC.nAxisId;
				 aRoadRef[nRoadId].aNode[_nIndex+1].pAftermover:=aRoadRef[nRoadId].aNode[_nIndex].pMover;
				 aRoadRef[nRoadId].aNode[_nIndex+1].pPremover:=_stNode.pMover;
				 aRoadRef[nRoadId].aNode[_nIndex+1].pMover:=pAixs;
				 aRoadRef[nRoadId].aNode[_nIndex].pPremover:=pAixs;
				 aRoadRef[nRoadId].aNode[_nIndex+2].pAftermover:=pAixs;
				 
				 // 增加前置后置同步更新  07.11
				aRoadRef[nRoadId].aNode[_nIndex+1].pMover^.stAxisStatus.pPremover:=aRoadRef[nRoadId].aNode[_nIndex+1].pPremover;
				aRoadRef[nRoadId].aNode[_nIndex+1].pMover^.stAxisStatus.pAftermover:=aRoadRef[nRoadId].aNode[_nIndex+1].pAftermover;
				aRoadRef[nRoadId].aNode[_nIndex].pMover^.stAxisStatus.pPremover:=aRoadRef[nRoadId].aNode[_nIndex].pPremover;
				aRoadRef[nRoadId].aNode[_nIndex+2].pMover^.stAxisStatus.pAftermover:=aRoadRef[nRoadId].aNode[_nIndex+2].pAftermover;
				EXIT;
			END_IF	
		END_FOR
		
	END_IF
	pAixs^.stNcTOPLC.fModuloFactor:=aRoadRef[nRoadId].fLength;
END_IF

// 07.03 增加日志
IF GVL_MC.cDebug  THEN
	    
		  _sMessage:=CONCAT(DWORD_TO_STRING(pAixs^.stNcTOPLC.nAxisId),',insert');
		  _sMessage:=CONCAT(_sMessage,',');
		  _sMessage:=CONCAT(_sMessage,LREAL_TO_STRING(pAixs^.stNcTOPLC.fActPos));
		  _sMessage:=CONCAT(_sMessage,',');
		  _sMessage:=CONCAT(_sMessage,UINT_TO_STRING(_nMoverCounter));
          _sMessage:=CONCAT(_sMessage,',');	 
		  _sMessage:=CONCAT(_sMessage,UINT_TO_STRING(aRoadRef[nRoadId].nMoverCounter));
   	      _sMessage:=CONCAT(_sMessage,',');
		  _sMessage:=CONCAT(_sMessage,UINT_TO_STRING(_nPos));
		  _sMessage:=CONCAT(_sMessage,',');
		  _sMessage:=CONCAT(_sMessage,DWORD_TO_STRING(_nAxisId));
		  _sMessage:=CONCAT(_sMessage,',');
		  _sMessage:=CONCAT(_sMessage,UINT_TO_STRING(nRoadId));
		  _sMessage:=CONCAT(_sMessage,':list');
		  _sMessage:=CONCAT(_sMessage,_sMessage1);
		  ADSLOGSTR(ADSLOG_MSGTYPE_HINT, _sMessage, '');
END_IF

M_InsertNode:=true;






