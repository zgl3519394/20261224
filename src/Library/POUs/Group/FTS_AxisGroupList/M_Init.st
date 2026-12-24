// PATH: _root/Device/Plc Logic/Application/Library/POUs/Group/FTS_AxisGroupList/M_Init
// === DECLARATION ===
METHOD M_Init : BOOL
VAR_IN_OUT
	aRoadRef: ARRAY[1..GVL_MC.cRoadNum] OF ST_RoadRef;
	aAxis: ARRAY[1..GVL_MC.MAX_MOVER] OF ST_Axis;
END_VAR
VAR_STAT
	_aRoad: ARRAY[1..GVL_MC.cRoadNum] OF ST_Road;
	_aAxisGroup: ARRAY[1..GVL_MC.cRoadNum] OF ST_AxisGroup;
END_VAR

// === IMPLEMENTATION ===
_fbTrig(CLK:=bExecute , Q=> );
IF _fbTrig.Q AND(_nStep=0)THEN
	_nStep:=10;
END_IF 

CASE _nStep OF 
	0:
	    IF NOT bExecute THEN 
			bError:=FALSE;
			nErrorID:=0;
		END_IF
	    RETURN ;
				
    10:
	    bBusy:=TRUE;
		bDone :=FALSE;
	    bError:=FALSE;
		nErrorID :=0;
		_bLoad:=TRUE;
		_nCount:=0;
	
		// road清除
		_nRoadNum:=0;
		_nMoverNum:=0;
		FOR _nIndex:=1 TO GVl_MC.cRoadNum  DO
			_aRoad[_nIndex].nId:=0;
			_aRoad[_nIndex].fLength:=0;
			_aAxisGroup[_nIndex].nGroupId:=0;
			//_aAxisGroup[_nIndex].aAxis:=_aAxisNo;   //09.26

			MEMSET(ADR(_aAxisGroup[_nIndex].aAxis),0,SIZEOF(_aAxisGroup[_nIndex].aAxis));  //09.24
			_aAxisGroup[_nIndex].nCount:=0;
			
		END_FOR
		MEMSET(ADR(aRoadRef),0,SIZEOF(aRoadRef));  // 26.06.16 
		_nStep:=_nStep+10;
		
	20:  //读取track配置文件
	     IF _bLoad  THEN
			 _bLoaded :=_fbJson.LoadDocumentFromFile(sFile:=sJsonPath , bExec:=_bLoad , hrErrorCode=>hrErrorCode );
		 ELSE
			 IF (hrErrorCode<>0) THEN
				 _nStep:=100;
				 nErrorId:=DINT_TO_UDINT(hrErrorCode);
				 
			 ELSE
				 IF _bLoaded THEN
			        _nStep:=_nStep+10;
					_bLoaded:=FALSE;
				 ELSE
					_nStep:=100;
                    nErrorId:=32588;
			     END_IF 
				 MEMSET(ADR(_aRoad),0,SIZEOF(_aRoad));
				 FOR  _nIndex:=1 TO GVL_MC.MAX_MOVER  DO
					  MEMSET(ADR(aAxis[_nIndex].stAxisParam.stRoadParam.aRoad),0,SIZEOF(aAxis[_nIndex].stAxisParam.stRoadParam.aRoad));
				 END_FOR
				 //MEMSET(ADR(aRoadRef),0,SIZEOF(aRoadRef));
			 END_IF 
			 
		 END_IF 
		 
    30:  //读取并记录road信息
	     _sJsonRoot:=_fbJson.GetDocumentRoot();
		 _sjsonProp := _fbJson.FindMemberPath(_sJsonRoot, 'road');
         _nArraySize := UDINT_TO_UINT(_fbJson.GetArraySize( _sjsonProp));
	        
	     IF (_nArraySize<>0) THEN
				FOR  _nIndex:=0 TO (_nArraySize-1)  DO
				  _pJsonValue := _fbJson.GetArrayValueByIdx(_sjsonProp,_nIndex);
				  _sJsonSubRoot:=_fbJson.FindMemberPath(_pJsonValue, 'id');
				  IF (_sJsonSubRoot <> 0) THEN
					_nRoadID:=STRING_TO_UINT(_fbJson.Getstring(_sJsonSubRoot));
				  END_IF
				  _sJsonSubRoot:=_fbJson.FindMemberPath(_pJsonValue, 'length');
				  IF (_sJsonSubRoot <> 0) THEN
					_fRoadLenth:=STRING_TO_REAL(_fbJson.Getstring(_sJsonSubRoot));
				  END_IF
				  //_aRoad[_nIndex+1].nId:=_nRoadID;
				 // _aRoad[_nIndex+1].fLength:=_fRoadLenth;
				  //aRoadRef[_nIndex+1].fLength:=_fRoadLenth;
				  //_nRoadNum:=_nRoadNum+1;
				  IF _nRoadID<=GVL_MC.cRoadNum AND _nRoadID>0 THEN
				     _aRoad[_nRoadID].nId:=_nRoadID;
				     _aRoad[_nRoadID].fLength:=_fRoadLenth;
					 aRoadRef[_nRoadID].fLength:=_fRoadLenth;
				     _nRoadNum:=_nRoadNum+1;
				  ELSE
					  _bRoadNumErr:=TRUE;
					  EXIT;
				  END_IF
				  
				  
				END_FOR
		 END_IF 
		 _nStep:=_nStep+10;
		 IF (_nRoadNum=0)THEN
			 nErrorID:=32586;
			 _nStep:=100;
		 END_IF
		 IF _bRoadNumErr THEN 
			 nErrorID:=32587;
			 _nStep:=100;
			 _bRoadNumErr:=FALSE;
		 END_IF
		
    40:  //遍历road上动子数量
	     _nSysType:=aAxis[1].stAxisParam.stRoadParam.nSysType;
	     FOR _nIndex:=1 TO GVl_MC.cRoadNum  DO
			_nCount:=0;

            IF (_aRoad[_nIndex].nId<>0)THEN 
				_aAxisGroup[_nIndex].nGroupId:=_aRoad[_nIndex].nId;
				
			    FOR _nSubIndex:=1 TO GVL_MC.MAX_MOVER  DO
					 //aAxis[_nSubIndex].stNcTOPLC.nCuRoadID:=aAxis[_nSubIndex].stCodToNCParam.nRoadID;   //01.02
					 IF(aAxis[_nSubIndex].stNcTOPLC.nAxisId<>0)AND(aAxis[_nSubIndex].stNcTOPLC.nCuRoadID=_aRoad[_nIndex].nId)THEN
			             _nCount:=_nCount+1;
						 _nMoverNum:=_nMoverNum+1;
						 _aAxisGroup[_nIndex].nCount:=_nCount;
			             _aAxisGroup[_nIndex].aAxis[_nCount]:=aAxis[_nSubIndex];
			         END_IF
					  aAxis[_nSubIndex].stAxisParam.stRoadParam.aRoad[_nIndex].fLength:=_aRoad[_nIndex].fLength;
					  aAxis[_nSubIndex].stAxisParam.stRoadParam.aRoad[_nIndex].nId:=_nIndex;
				END_FOR
				//判断动子数量是否异常
				IF (_nCount=0)THEN 
					CONTINUE;
				END_IF
				//判断当前road动子数量是否大于2
                //IF (_nCount>=2)THEN
				FOR _nIndex_i:=1 TO _nCount DO     //按位置大小排序
					   FOR (_nIndex_j:=_nIndex_i+1) TO _nCount   DO 
						  IF (_aAxisGroup[_nIndex].aAxis[_nIndex_i].stCodToNCParam.fActualPos >_aAxisGroup[_nIndex].aAxis[_nIndex_j].stCodToNCParam.fActualPos)THEN 
							_stAxis:=_aAxisGroup[_nIndex].aAxis[_nIndex_i];
							_aAxisGroup[_nIndex].aAxis[_nIndex_i]:=_aAxisGroup[_nIndex].aAxis[_nIndex_j];
							_aAxisGroup[_nIndex].aAxis[_nIndex_j]:=_stAxis;
						  END_IF
					   END_FOR 
				END_FOR
				//aRoadRef[_nIndex].fLength:=_aRoad[_nIndex].fLength;
			    aRoadRef[_nIndex].nMoverCounter:=_nCount;
				aRoadRef[_nIndex].pFirstAixs:=ADR(aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nCount].stNcTOPLC.nAxisId)]);
			    aRoadRef[_nIndex].pLastAixs:=ADR(aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[1].stNcTOPLC.nAxisId)]);
			    //判断当前road动子数量是否大于2
                IF (_nCount>=2)THEN
				    FOR _nIndex_i:=1 TO _nCount DO     //前置、后置分配
						
						IF(_nSysType=3) THEN   //环形
							IF ((_nIndex_i+1)<=_nCount)THEN
								aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i].stNcTOPLC.nAxisId)].stAxisStatus.pPremover:=ADR(aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i+1].stNcTOPLC.nAxisId)]);
								 
							ELSE
								aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i].stNcTOPLC.nAxisId)].stAxisStatus.pPremover:=ADR(aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[1].stNcTOPLC.nAxisId)]);
							END_IF 
							IF (_nIndex_i>=2)THEN
							   aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i].stNcTOPLC.nAxisId)].stAxisStatus.pAftermover:=ADR(aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i-1].stNcTOPLC.nAxisId)]);
							ELSE
							   aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i].stNcTOPLC.nAxisId)].stAxisStatus.pAftermover:=ADR(aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nCount].stNcTOPLC.nAxisId)]);
							END_IF
							aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i].stNcTOPLC.nAxisId)].stNcTOPLC.fModuloFactor:=_aRoad[_nIndex].fLength;
							aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i].stNcTOPLC.nAxisId)].stAxisParam.stRoadParam.aRoad[_nIndex].fLength:=_aRoad[_nIndex].fLength;
							aRoadRef[_nIndex].aNode[_nIndex_i].nAxisId:=DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i].stNcTOPLC.nAxisId);
							aRoadRef[_nIndex].aNode[_nIndex_i].pMover:=ADR(aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i].stNcTOPLC.nAxisId)]);
							aRoadRef[_nIndex].aNode[_nIndex_i].pPremover:=aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i].stNcTOPLC.nAxisId)].stAxisStatus.pPremover;
					        aRoadRef[_nIndex].aNode[_nIndex_i].pAftermover:=aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i].stNcTOPLC.nAxisId)].stAxisStatus.pAftermover;
						ELSE
							IF ((_nIndex_i+1)<=_nCount)THEN    //前置
								aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i].stNcTOPLC.nAxisId)].stAxisStatus.pPremover:=ADR(aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i+1].stNcTOPLC.nAxisId)]);
							ELSE
								aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i].stNcTOPLC.nAxisId)].stAxisStatus.pPremover:=0;
							END_IF 
							
							IF (_nIndex_i>=2)THEN            //后置
							    aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i].stNcTOPLC.nAxisId)].stAxisStatus.pAftermover:=ADR(aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i-1].stNcTOPLC.nAxisId)]);
							ELSE
								aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i].stNcTOPLC.nAxisId)].stAxisStatus.pAftermover:=0;
							END_IF
							aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i].stNcTOPLC.nAxisId)].stNcTOPLC.fModuloFactor:=_aRoad[_nIndex].fLength;
							aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i].stNcTOPLC.nAxisId)].stAxisParam.stRoadParam.aRoad[_nIndex].fLength:=_aRoad[_nIndex].fLength;
							aRoadRef[_nIndex].aNode[_nIndex_i].nAxisId:=DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i].stNcTOPLC.nAxisId);
							aRoadRef[_nIndex].aNode[_nIndex_i].pMover:=adr(aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i].stNcTOPLC.nAxisId)]);
							aRoadRef[_nIndex].aNode[_nIndex_i].pPremover:=aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i].stNcTOPLC.nAxisId)].stAxisStatus.pPremover;
					        aRoadRef[_nIndex].aNode[_nIndex_i].pAftermover:=aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[_nIndex_i].stNcTOPLC.nAxisId)].stAxisStatus.pAftermover;
						END_IF
					END_FOR
				ELSE
					aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[1].stNcTOPLC.nAxisId)].stAxisStatus.pPremover:=0;
                    aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[1].stNcTOPLC.nAxisId)].stAxisStatus.pAftermover:=0;
					aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[1].stNcTOPLC.nAxisId)].stNcTOPLC.fModuloFactor:=_aRoad[_nIndex].fLength;
					aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[1].stNcTOPLC.nAxisId)].stAxisParam.stRoadParam.aRoad[_nIndex].fLength:=_aRoad[_nIndex].fLength;
					aRoadRef[_nIndex].aNode[1].nAxisId:=DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[1].stNcTOPLC.nAxisId);
					aRoadRef[_nIndex].aNode[1].pMover:=ADR(aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[1].stNcTOPLC.nAxisId)]);
					aRoadRef[_nIndex].aNode[1].pPremover:=aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[1].stNcTOPLC.nAxisId)].stAxisStatus.pPremover;
					aRoadRef[_nIndex].aNode[1].pAftermover:=aAxis[DWORD_TO_UINT(_aAxisGroup[_nIndex].aAxis[1].stNcTOPLC.nAxisId)].stAxisStatus.pAftermover;
				END_IF
				
			END_IF
            
		END_FOR
		_nStep:=_nStep+10;
		IF (_nMoverNum=0)THEN 
			 nErrorID:=32587;
			 _nStep:=100;		
		END_IF
		
    50:	
		
	    bBusy:=FALSE;
		bDone :=TRUE;
        _fbDoneTon(IN:= FALSE, PT:=tcDoneTime , Q=> , ET=> );
	    _nStep:=_nStep+10;
		 
    60:
	    _fbDoneTon(IN:=TRUE , PT:=tcDoneTime , Q=> , ET=> );
	    IF _fbDoneTon.Q THEN
			_fbDoneTon(IN:= FALSE, PT:=tcDoneTime , Q=> , ET=> );
			bDone :=FALSE;
			_nStep:=0;
			_nCount:=0;
		END_IF
   
	100:
	    bBusy:=FALSE;
		bDone :=FALSE;
		bError:=TRUE;
		//nErrorId:=DINT_TO_UDINT(hrErrorCode);
		_nStep:=0;

END_CASE
