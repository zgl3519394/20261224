// PATH: _root/Device/Plc Logic/Application/Library/POUs/CAM/FTS_MCCamIn/A_BufferUpdate
// === IMPLEMENTATION ===
IF NOT _bPathCalDone THEN
  _fStartPos_1:=stSlaveAxis.stNcTOPLC.fActPos;
  _fMasterStartPos_1:=stMasterAxis.stNcTOPLC.fActPos;
END_IF 
stSlaveAxis.stPLCTONC.stCamParam.nElements:=stCamTableID.nElements;
stSlaveAxis.stPLCTONC.stCamParam.nPointType:=stCamTableID.nPointType;

IF NOT _bPathCalDone THEN
	_fbUpdateTrig(CLK:= FALSE, Q=> );
END_IF

_fbUpdateTrig(CLK:= (stSlaveAxis.stNcTOPLC.nCuSegIndex>(_nCuPointIndex-2) OR NOT _bPathCalDone), Q=> );
IF _fbUpdateTrig.Q THEN 
	stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer:=_stCamNoParam.aCamBuffer;
	IF (_eMotionMode=E_StartMode.MC_STARTMODE_RELATIVE)THEN   //主、从相对模式
		IF (stCamTableID.nPointType=1)THEN
			    IF FTS_LTrunc(_astCamXYVA[0].fDx)<>0 THEN 
					_bCamInError:=TRUE;
				    nErrorID:=30442; 
				    RETURN;
				END_IF
				IF FTS_LTrunc(_astCamXYVA[0].fDy)<>0 THEN 
					_bCamInError:=TRUE;
				    nErrorID:=30443; 
				    RETURN;
				END_IF
			FOR _nIndex:=0 TO cPointBuffer  DO
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDy:=_astCamXYVA[_nIndex+_nCuPointIndex].fDy+_fStartPos_1;
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDv:=_astCamXYVA[_nIndex+_nCuPointIndex].fDv;
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDa:=_astCamXYVA[_nIndex+_nCuPointIndex].fDa;
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDj:=_astCamXYVA[_nIndex+_nCuPointIndex].fDj;
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_astCamXYVA[_nIndex+_nCuPointIndex].fDx+_fMasterStartPos_1;
			     stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].nMotionFunctionType:=_astCamXYVA[_nIndex+_nCuPointIndex].nMotionFunctionType;
			END_FOR
			 // 主轴位置补偿
			 IF (_nCuPointIndex=0)THEN
				FOR _nIndex:=1 TO cPointBuffer  DO	
				    stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_astCamXYVA[_nIndex+_nCuPointIndex].fDx+_fMasterStartPos_1-_fClibPos;
				END_FOR	
			ELSE
				FOR _nIndex:=0 TO cPointBuffer  DO
				    stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_astCamXYVA[_nIndex+_nCuPointIndex].fDx+_fMasterStartPos_1-_fClibPos;
						  
				END_FOR
			END_IF
			
		ELSIF(stCamTableID.nPointType=2)THEN 
			   IF FTS_LTrunc(_stCamXY.afPoint[0,0])<>0 THEN 
					_bCamInError:=TRUE;
				    nErrorID:=30442; 
				    RETURN;
				END_IF
				IF FTS_LTrunc(_stCamXY.afPoint[0,1])<>0 THEN 
					_bCamInError:=TRUE;
				    nErrorID:=30443; 
				    RETURN;
				END_IF
			FOR _nIndex:=0 TO cPointBuffer  DO
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_stCamXY.afPoint[_nIndex+_nCuPointIndex,0]+_fMasterStartPos_1;
			     stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDy:=_stCamXY.afPoint[_nIndex+_nCuPointIndex,1]+_fStartPos_1;
			END_FOR
			// 主轴位置补偿
			 IF (_nCuPointIndex=0)THEN
				FOR _nIndex:=1 TO cPointBuffer  DO	
				    stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_stCamXY.afPoint[_nIndex+_nCuPointIndex,0]+_fMasterStartPos_1-_fClibPos;
				END_FOR	
			ELSE
				FOR _nIndex:=0 TO cPointBuffer  DO
				    stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_stCamXY.afPoint[_nIndex+_nCuPointIndex,0]+_fMasterStartPos_1-_fClibPos;
						  
				END_FOR
			END_IF
		ELSE
			;
		END_IF
		
	ELSIF (_eMotionMode=E_StartMode.MC_STARTMODE_MASTERABS_SLAVEREL)THEN  //主绝对、从相对
		IF (stCamTableID.nPointType=1)THEN
			IF FTS_LTrunc(_astCamXYVA[0].fDy)<>0 THEN 
				_bCamInError:=TRUE;
				nErrorID:=30443; 
				RETURN;
			END_IF
			IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
					IF(_astCamXYVA[0].fDx-_fMasterStartPos_1)>=cMasterPosDealt THEN 
						RETURN;
                    ELSE
                        IF (ABS(_fMasterStartPos_1-_astCamXYVA[0].fDx)>cMasterPosDealt) THEN
				           _bCamInError:=TRUE;
					        nErrorID:=30440; 
				            RETURN;
						END_IF
					END_IF
					
			 ELSE
					IF(_fMasterStartPos_1-_astCamXYVA[0].fDx)>=cMasterPosDealt THEN 
						RETURN;
                    ELSE
                        IF (ABS(_fMasterStartPos_1-_astCamXYVA[0].fDx)>cMasterPosDealt) THEN
				           _bCamInError:=TRUE;
					        nErrorID:=30440; 
				            RETURN;
						END_IF
					END_IF
			END_IF
			
			FOR _nIndex:=0 TO cPointBuffer  DO
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDy:=_astCamXYVA[_nIndex+_nCuPointIndex].fDy+_fStartPos_1;
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDv:=_astCamXYVA[_nIndex+_nCuPointIndex].fDv;
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDa:=_astCamXYVA[_nIndex+_nCuPointIndex].fDa;
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDj:=_astCamXYVA[_nIndex+_nCuPointIndex].fDj;
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_astCamXYVA[_nIndex+_nCuPointIndex].fDx;
			     stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].nMotionFunctionType:=_astCamXYVA[_nIndex+_nCuPointIndex].nMotionFunctionType;
			END_FOR
		ELSIF(stCamTableID.nPointType=2)THEN 
			IF FTS_LTrunc(_stCamXY.afPoint[0,1])<>0 THEN 
					_bCamInError:=TRUE;
				    nErrorID:=30443; 
				    RETURN;
		    END_IF
			IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
					IF(_stCamXY.afPoint[0,0]-_fMasterStartPos_1)>=cMasterPosDealt THEN 
						RETURN;
                    ELSE
                        IF (ABS(_fMasterStartPos_1-_stCamXY.afPoint[0,0])>cMasterPosDealt) THEN
				           _bCamInError:=TRUE;
					        nErrorID:=30440; 
				            RETURN;
						END_IF
					END_IF
			 ELSE
					IF(_fMasterStartPos_1-_stCamXY.afPoint[0,0])>=cMasterPosDealt THEN 
						RETURN;
                    ELSE
                        IF (ABS(_fMasterStartPos_1-_stCamXY.afPoint[0,0])>cMasterPosDealt) THEN
				           _bCamInError:=TRUE;
					        nErrorID:=30440; 
				            RETURN;
						END_IF
					END_IF
		     END_IF
			FOR _nIndex:=0 TO cPointBuffer  DO
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_stCamXY.afPoint[_nIndex+_nCuPointIndex,0];
			     stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDy:=_stCamXY.afPoint[_nIndex+_nCuPointIndex,1]+_fStartPos_1;
			END_FOR
		ELSE
			;
		END_IF
	ELSIF (_eMotionMode=E_StartMode.MC_STARTMODE_ABSOLUTE)THEN  //主绝对、从绝对
		IF (stCamTableID.nPointType=1)THEN
			IF (ABS(_fStartPos_1-_astCamXYVA[0].fDy)>cSlavePosDealt) THEN
				        _bCamInError:=TRUE;
				         nErrorID:=30441; 
				       RETURN;
			END_IF
			IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
					IF(_astCamXYVA[0].fDx-_fMasterStartPos_1)>cMasterPosDealt THEN 
						RETURN;
                    ELSE
                        IF (ABS(_fMasterStartPos_1-_astCamXYVA[0].fDx)>=cMasterPosDealt) THEN
				           _bCamInError:=TRUE;
					        nErrorID:=30440; 
				            RETURN;
						END_IF
					END_IF
			ELSE
					IF(_fMasterStartPos_1-_astCamXYVA[0].fDx)>=cMasterPosDealt THEN 
						RETURN;
                    ELSE
                        IF (ABS(_fMasterStartPos_1-_astCamXYVA[0].fDx)>cMasterPosDealt) THEN
				           _bCamInError:=TRUE;
					        nErrorID:=30440; 
				            RETURN;
						END_IF
					END_IF
					
		    END_IF
			FOR _nIndex:=0 TO cPointBuffer  DO
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDy:=_astCamXYVA[_nIndex+_nCuPointIndex].fDy;
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDv:=_astCamXYVA[_nIndex+_nCuPointIndex].fDv;
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDa:=_astCamXYVA[_nIndex+_nCuPointIndex].fDa;
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDj:=_astCamXYVA[_nIndex+_nCuPointIndex].fDj;
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_astCamXYVA[_nIndex+_nCuPointIndex].fDx;
			     stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].nMotionFunctionType:=_astCamXYVA[_nIndex+_nCuPointIndex].nMotionFunctionType;
			END_FOR
			// 动态进入
			IF (eStartMode=E_StartMode.MC_RAMPIN) AND(_nCuPointIndex=0)THEN
                  IF (eDirection=E_Direction.DIRECTION_POSITIVE) THEN
						IF (stMasterAxis.stNcTOPLC.fActVelo<>0)AND (stSlaveAxis.stNcTOPLC.fActPos<_astCamXYVA[0].fDy)THEN
						   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[0].fDv:=stSlaveAxis.stNcTOPLC.fActVelo/stMasterAxis.stNcTOPLC.fActVelo;
						   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[0].fDy:=stSlaveAxis.stNcTOPLC.fActPos;
						
						END_IF
				   ELSE
					   IF (stMasterAxis.stNcTOPLC.fActVelo<>0)AND (stSlaveAxis.stNcTOPLC.fActPos>_astCamXYVA[0].fDy)THEN
						   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[0].fDv:=stSlaveAxis.stNcTOPLC.fActVelo/stMasterAxis.stNcTOPLC.fActVelo;
						   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[0].fDy:=stSlaveAxis.stNcTOPLC.fActPos;
						
						END_IF
				   END_IF
			END_IF
		ELSIF(stCamTableID.nPointType=2)THEN 
			IF (ABS(_fStartPos_1-_stCamXY.afPoint[0,1])>cSlavePosDealt) THEN
				       _bCamInError:=TRUE;
				        nErrorID:=30441; 
				        RETURN;
		    END_IF
			IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
					IF(_stCamXY.afPoint[0,0]-_fMasterStartPos_1)>=cMasterPosDealt THEN 
						RETURN;
                    ELSE
                        IF (ABS(_fMasterStartPos_1-_stCamXY.afPoint[0,0])>cMasterPosDealt) THEN
				           _bCamInError:=TRUE;
					        nErrorID:=30440; 
				            RETURN;
						END_IF
					END_IF
					
			    ELSE
					IF(_fMasterStartPos_1-_stCamXY.afPoint[0,0])>=cMasterPosDealt THEN 
						RETURN;
                    ELSE
                        IF (ABS(_fMasterStartPos_1-_stCamXY.afPoint[0,0])>cMasterPosDealt) THEN
				           _bCamInError:=TRUE;
					        nErrorID:=30440; 
				            RETURN;
						END_IF
					END_IF
					
				END_IF
			FOR _nIndex:=0 TO cPointBuffer  DO
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_stCamXY.afPoint[_nIndex+_nCuPointIndex,0];
			     stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDy:=_stCamXY.afPoint[_nIndex+_nCuPointIndex,1];
			END_FOR
			// 动态进入
			IF (eStartMode=E_StartMode.MC_RAMPIN) AND (_nCuPointIndex=0)THEN
                  IF (eDirection=E_Direction.DIRECTION_POSITIVE) THEN
						IF (stMasterAxis.stNcTOPLC.fActVelo<>0)AND (stSlaveAxis.stNcTOPLC.fActPos<_stCamXY.afPoint[0,1]) THEN
						   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[0].fDv:=stSlaveAxis.stNcTOPLC.fActVelo/ABS(stMasterAxis.stNcTOPLC.fActVelo);
						   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[0].fDy:=stSlaveAxis.stNcTOPLC.fActPos;
						
						END_IF
				   ELSE
					   IF (stMasterAxis.stNcTOPLC.fActVelo<>0)AND (stSlaveAxis.stNcTOPLC.fActPos>_stCamXY.afPoint[0,1])THEN
						   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[0].fDv:=stSlaveAxis.stNcTOPLC.fActVelo/ABS(stMasterAxis.stNcTOPLC.fActVelo);
						   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[0].fDy:=stSlaveAxis.stNcTOPLC.fActPos;
						
						END_IF
				   END_IF
			END_IF
		ELSE
			;
		END_IF
	ELSE                        //主相对、从绝对
		IF (stCamTableID.nPointType=1)THEN
			IF (ABS(_fStartPos_1-_astCamXYVA[0].fDy)>cSlavePosDealt) THEN
				   _bCamInError:=TRUE;
				        nErrorID:=30441; 
				        RETURN;
			END_IF
			IF FTS_LTrunc(_astCamXYVA[0].fDx)<>0 THEN 
					_bCamInError:=TRUE;
				    nErrorID:=30442; 
				    RETURN;
			END_IF
			FOR _nIndex:=0 TO cPointBuffer  DO
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDy:=_astCamXYVA[_nIndex+_nCuPointIndex].fDy;
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDv:=_astCamXYVA[_nIndex+_nCuPointIndex].fDv;
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDa:=_astCamXYVA[_nIndex+_nCuPointIndex].fDa;
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDj:=_astCamXYVA[_nIndex+_nCuPointIndex].fDj;
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_astCamXYVA[_nIndex+_nCuPointIndex].fDx+_fMasterStartPos_1;
			     stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].nMotionFunctionType:=_astCamXYVA[_nIndex+_nCuPointIndex].nMotionFunctionType;
			END_FOR
			// 主轴位置补偿
			 IF (_nCuPointIndex=0)THEN
				FOR _nIndex:=1 TO cPointBuffer  DO	
				    stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_astCamXYVA[_nIndex+_nCuPointIndex].fDx+_fMasterStartPos_1-_fClibPos;
				END_FOR	
			ELSE
				FOR _nIndex:=0 TO cPointBuffer  DO
				    stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_astCamXYVA[_nIndex+_nCuPointIndex].fDx+_fMasterStartPos_1-_fClibPos;
						  
				END_FOR
			END_IF
			// 动态进入
			IF (eStartMode=E_StartMode.MC_RAMPIN) AND(_nCuPointIndex=0)THEN
                  IF (eDirection=E_Direction.DIRECTION_POSITIVE) THEN
						IF (stMasterAxis.stNcTOPLC.fActVelo<>0)AND (stSlaveAxis.stNcTOPLC.fActPos<_astCamXYVA[0].fDy)THEN
						   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[0].fDv:=stSlaveAxis.stNcTOPLC.fActVelo/stMasterAxis.stNcTOPLC.fActVelo;
						   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[0].fDy:=stSlaveAxis.stNcTOPLC.fActPos;
						
						END_IF
				   ELSE
					   IF (stMasterAxis.stNcTOPLC.fActVelo<>0)AND (stSlaveAxis.stNcTOPLC.fActPos>_astCamXYVA[0].fDy)THEN
						   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[0].fDv:=stSlaveAxis.stNcTOPLC.fActVelo/stMasterAxis.stNcTOPLC.fActVelo;
						   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[0].fDy:=stSlaveAxis.stNcTOPLC.fActPos;
						
						END_IF
				   END_IF
			END_IF
		ELSIF(stCamTableID.nPointType=2)THEN 
			IF (ABS(_fStartPos_1-_stCamXY.afPoint[0,1])>cSlavePosDealt) THEN
				    _bCamInError:=TRUE;
				        nErrorID:=30441; 
				        RETURN;
			END_IF
			IF FTS_LTrunc(_stCamXY.afPoint[0,0])<>0 THEN 
					_bCamInError:=TRUE;
				    nErrorID:=30442; 
				    RETURN;
			END_IF
			FOR _nIndex:=0 TO cPointBuffer  DO
				 stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_stCamXY.afPoint[_nIndex+_nCuPointIndex,0]+_fMasterStartPos_1;
			     stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDy:=_stCamXY.afPoint[_nIndex+_nCuPointIndex,1];
			END_FOR
			 // 主轴位置补偿
			IF (_nCuPointIndex=0)THEN
				FOR _nIndex:=1 TO cPointBuffer  DO	
				    stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_stCamXY.afPoint[_nIndex+_nCuPointIndex,0]+_fMasterStartPos_1-_fClibPos;
				END_FOR	
			ELSE
				FOR _nIndex:=0 TO cPointBuffer  DO
				    stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_stCamXY.afPoint[_nIndex+_nCuPointIndex,0]+_fMasterStartPos_1-_fClibPos;
						  
				END_FOR
			END_IF	
			// 动态进入
			IF (eStartMode=E_StartMode.MC_RAMPIN) AND (_nCuPointIndex=0)THEN
                  IF (eDirection=E_Direction.DIRECTION_POSITIVE) THEN
						IF (stMasterAxis.stNcTOPLC.fActVelo<>0)AND (stSlaveAxis.stNcTOPLC.fActPos<_stCamXY.afPoint[0,1]) THEN
						   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[0].fDv:=stSlaveAxis.stNcTOPLC.fActVelo/ABS(stMasterAxis.stNcTOPLC.fActVelo);
						   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[0].fDy:=stSlaveAxis.stNcTOPLC.fActPos;
						
						END_IF
				   ELSE
					   IF (stMasterAxis.stNcTOPLC.fActVelo<>0)AND (stSlaveAxis.stNcTOPLC.fActPos>_stCamXY.afPoint[0,1])THEN
						   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[0].fDv:=stSlaveAxis.stNcTOPLC.fActVelo/ABS(stMasterAxis.stNcTOPLC.fActVelo);
						   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[0].fDy:=stSlaveAxis.stNcTOPLC.fActPos;
						
						END_IF
				   END_IF
			END_IF
		ELSE
			;
		END_IF
	END_IF 
    _nCuPointIndex:=_nCuPointIndex+cPointBuffer-1;
    stSlaveAxis.stPLCTONC.stCamParam.nBuffNum:=stSlaveAxis.stPLCTONC.stCamParam.nBuffNum+1;
    stSlaveAxis.stPLCTONC.stCamParam.bCamLoad:=TRUE;
    _bPathCalDone:=TRUE;
END_IF

