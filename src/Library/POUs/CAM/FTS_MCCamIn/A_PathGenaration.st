// PATH: _root/Device/Plc Logic/Application/Library/POUs/CAM/FTS_MCCamIn/A_PathGenaration
// === IMPLEMENTATION ===
// collision check  注意方向
_fStartPos:=FTS_LTrunc(stSlaveAxis.stNcTOPLC.fActPos);
_fMasterStartPos:=FTS_LTrunc(stMasterAxis.stNcTOPLC.fActPos);
_nPointNum:=stCamTableID.nElements;
stSlaveAxis.stPLCTONC.stCamParam.bPeriodic:=stCamTableID.bPeriodic;
//_fClibPos:=_fMasterStartPos-_fFirsCyclePos;

IF NOT _bMasterClib THEN      //25.01.02
	_fClibPos:=_fMasterStartPos-_fFirsCyclePos;
	_bMasterClib:=TRUE;
END_IF

IF (_nPointNum<=cPointBuffer) THEN
   IF  NOT _bPathCalDone THEN
	    stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer:=_stCamNoParam.aCamBuffer;
		stSlaveAxis.stPLCTONC.stCamParam.nElements:=stCamTableID.nElements;
		stSlaveAxis.stPLCTONC.stCamParam.nPointType:=stCamTableID.nPointType;
		IF (_eMotionMode=E_StartMode.MC_STARTMODE_RELATIVE)THEN        //主、从相对模式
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
				FOR _nIndex:=0 TO _nPointNum  DO
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDv:=_astCamXYVA[_nIndex].fDv;
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDy:=_astCamXYVA[_nIndex].fDy+_fStartPos;
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDa:=_astCamXYVA[_nIndex].fDa;
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDj:=_astCamXYVA[_nIndex].fDj;
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_astCamXYVA[_nIndex].fDx+_fMasterStartPos;
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].nMotionFunctionType:=_astCamXYVA[_nIndex].nMotionFunctionType;
				END_FOR
				 // 主轴位置补偿
				FOR _nIndex:=1 TO _nPointNum  DO
					
					   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_astCamXYVA[_nIndex].fDx+_fMasterStartPos-_fClibPos;
				END_FOR	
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
				
				FOR _nIndex:=0 TO _nPointNum  DO
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_stCamXY.afPoint[_nIndex,0]+_fMasterStartPos;
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDy:=_stCamXY.afPoint[_nIndex,1]+_fStartPos;
					
				END_FOR
				  // 主轴位置补偿
				FOR _nIndex:=1 TO _nPointNum  DO
					   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_stCamXY.afPoint[_nIndex,0]+_fMasterStartPos-_fClibPos;	  
				END_FOR	
			ELSE
				;
			END_IF
		ELSIF (_eMotionMode=E_StartMode.MC_STARTMODE_MASTERABS_SLAVEREL)THEN  //主绝对、从相对
			IF FTS_LTrunc(_astCamXYVA[0].fDy)<>0 THEN 
					    _bCamInError:=TRUE;
				        nErrorID:=30443; 
				        RETURN;
		    END_IF
			IF (stCamTableID.nPointType=1)THEN
				IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
					IF (_astCamXYVA[0].fDx-_fMasterStartPos)>=cMasterPosDealt THEN 
						RETURN;
                    ELSE
                        IF (ABS(_fMasterStartPos-_astCamXYVA[0].fDx)>cMasterPosDealt) THEN
				           _bCamInError:=TRUE;
					        nErrorID:=30440; 
				            RETURN;
						END_IF
					END_IF
					
			    ELSE
					IF(_fMasterStartPos-_astCamXYVA[0].fDx)>=cMasterPosDealt THEN 
						RETURN;
                    ELSE
                        IF (ABS(_fMasterStartPos-_astCamXYVA[0].fDx)>cMasterPosDealt) THEN
				           _bCamInError:=TRUE;
					        nErrorID:=30440; 
				            RETURN;
						END_IF
					END_IF
					
				END_IF
				
				FOR _nIndex:=0 TO _nPointNum  DO
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDv:=_astCamXYVA[_nIndex].fDv;
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDy:=_astCamXYVA[_nIndex].fDy+_fStartPos;
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDa:=_astCamXYVA[_nIndex].fDa;
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDj:=_astCamXYVA[_nIndex].fDj;
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_astCamXYVA[_nIndex].fDx;
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].nMotionFunctionType:=_astCamXYVA[_nIndex].nMotionFunctionType;
				END_FOR
				
		    ELSIF(stCamTableID.nPointType=2)THEN
				IF FTS_LTrunc(_stCamXY.afPoint[0,1])<>0 THEN 
					_bCamInError:=TRUE;
				    nErrorID:=30443; 
				    RETURN;
				END_IF
				IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
					IF(_stCamXY.afPoint[0,0]-_fMasterStartPos)>=cMasterPosDealt THEN 
						RETURN;
                    ELSE
                        IF (ABS(_fMasterStartPos-_stCamXY.afPoint[0,0])>cMasterPosDealt) THEN
				           _bCamInError:=TRUE;
					        nErrorID:=30440; 
				            RETURN;
						END_IF
					END_IF
			    ELSE
					IF(_fMasterStartPos-_stCamXY.afPoint[0,0])>=cMasterPosDealt THEN 
						RETURN;
                    ELSE
                        IF (ABS(_fMasterStartPos-_stCamXY.afPoint[0,0])>cMasterPosDealt) THEN
				           _bCamInError:=TRUE;
					        nErrorID:=30440; 
				            RETURN;
						END_IF
					END_IF
				END_IF
				FOR _nIndex:=0 TO _nPointNum  DO
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_stCamXY.afPoint[_nIndex,0];
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDy:=_stCamXY.afPoint[_nIndex,1]+_fStartPos;
					
				END_FOR
			   
			ELSE
				;
			
			END_IF
			
		ELSIF (_eMotionMode=E_StartMode.MC_STARTMODE_ABSOLUTE)THEN  //主绝对、从绝对
			IF (stCamTableID.nPointType=1)THEN
				IF (ABS(_fStartPos-_astCamXYVA[0].fDy)>cSlavePosDealt) THEN
				        _bCamInError:=TRUE;
				         nErrorID:=30441; 
				       RETURN;
				END_IF
				IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
					IF(_astCamXYVA[0].fDx-_fMasterStartPos)>=cMasterPosDealt THEN 
						RETURN;
                    ELSE
                        IF (ABS(_fMasterStartPos-_astCamXYVA[0].fDx)>cMasterPosDealt) THEN
				           _bCamInError:=TRUE;
					        nErrorID:=30440; 
				            RETURN;
						END_IF
					END_IF
			    ELSE
					IF(_fMasterStartPos-_astCamXYVA[0].fDx)>=cMasterPosDealt THEN 
						RETURN;
                    ELSE
                        IF (ABS(_fMasterStartPos-_astCamXYVA[0].fDx)>cMasterPosDealt) THEN
				           _bCamInError:=TRUE;
					        nErrorID:=30440; 
				            RETURN;
						END_IF
					END_IF
				END_IF
				
				FOR _nIndex:=0 TO _nPointNum  DO
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDv:=_astCamXYVA[_nIndex].fDv;
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDy:=_astCamXYVA[_nIndex].fDy;
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDa:=_astCamXYVA[_nIndex].fDa;
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDj:=_astCamXYVA[_nIndex].fDj;
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_astCamXYVA[_nIndex].fDx;
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].nMotionFunctionType:=_astCamXYVA[_nIndex].nMotionFunctionType;
				END_FOR
				
				// 动态进入
				IF (eStartMode=E_StartMode.MC_RAMPIN) THEN
                  IF (eDirection=E_Direction.DIRECTION_POSITIVE) THEN
						IF (stMasterAxis.stNcTOPLC.fActVelo<>0)AND (stSlaveAxis.stNcTOPLC.fActPos<_astCamXYVA[0].fDy)THEN
						   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[0].fDv:=stSlaveAxis.stNcTOPLC.fActVelo/ABS(stMasterAxis.stNcTOPLC.fActVelo);
						   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[0].fDy:=stSlaveAxis.stNcTOPLC.fActPos;
						
						END_IF
				   ELSE
					   IF (stMasterAxis.stNcTOPLC.fActVelo<>0)AND (stSlaveAxis.stNcTOPLC.fActPos>_astCamXYVA[0].fDy)THEN
						   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[0].fDv:=stSlaveAxis.stNcTOPLC.fActVelo/ABS(stMasterAxis.stNcTOPLC.fActVelo);
						   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[0].fDy:=stSlaveAxis.stNcTOPLC.fActPos;
						
						END_IF
				   END_IF
				END_IF
				
		    ELSIF(stCamTableID.nPointType=2)THEN
				IF (ABS(_fStartPos-_stCamXY.afPoint[0,1])>cSlavePosDealt) THEN
				       _bCamInError:=TRUE;
				        nErrorID:=30441; 
				        RETURN;
				END_IF
				IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
					IF(_stCamXY.afPoint[0,0]-_fMasterStartPos)>cMasterPosDealt THEN 
						RETURN;
                    ELSE
                        IF (ABS(_fMasterStartPos-_stCamXY.afPoint[0,0])>cMasterPosDealt) THEN
				           _bCamInError:=TRUE;
					        nErrorID:=30440; 
				            RETURN;
						END_IF
					END_IF
					
			    ELSE
					IF(_fMasterStartPos-_stCamXY.afPoint[0,0])>cMasterPosDealt THEN 
						RETURN;
                    ELSE
                        IF (ABS(_fMasterStartPos-_stCamXY.afPoint[0,0])>cMasterPosDealt) THEN
				           _bCamInError:=TRUE;
					        nErrorID:=30440; 
				            RETURN;
						END_IF
					END_IF
					
				END_IF
				FOR _nIndex:=0 TO _nPointNum  DO
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_stCamXY.afPoint[_nIndex,0];
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDy:=_stCamXY.afPoint[_nIndex,1];
					
				END_FOR
			    
				// 动态进入
				IF (eStartMode=E_StartMode.MC_RAMPIN) THEN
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
			
		ELSE                                                           //主相对、从绝对
			IF (stCamTableID.nPointType=1)THEN
				IF(eStartMode<>E_StartMode.MC_RAMPIN)THEN
					IF ABS(_fStartPos-_astCamXYVA[0].fDy)>cSlavePosDealt THEN
					   _bCamInError:=TRUE;
						nErrorID:=30441; 
					   RETURN;
					END_IF
					IF FTS_LTrunc(_astCamXYVA[0].fDx)<>0 THEN 
						_bCamInError:=TRUE;
						nErrorID:=30442; 
						RETURN;
					END_IF
				END_IF
				FOR _nIndex:=0 TO _nPointNum  DO
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDv:=_astCamXYVA[_nIndex].fDv;
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDy:=_astCamXYVA[_nIndex].fDy;
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDa:=_astCamXYVA[_nIndex].fDa;
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDj:=_astCamXYVA[_nIndex].fDj;
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_astCamXYVA[_nIndex].fDx+_fMasterStartPos;
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].nMotionFunctionType:=_astCamXYVA[_nIndex].nMotionFunctionType;
				END_FOR
				 // 主轴位置补偿
				FOR _nIndex:=1 TO _nPointNum  DO
					
					   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_astCamXYVA[_nIndex].fDx+_fMasterStartPos-_fClibPos;
					   //stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDy:=_astCamXYVA[_nIndex].fDy+stMasterAxis.stNcTOPLC.fActVelo*0.0476-5658;
				END_FOR	
				
				// 动态进入
				IF (eStartMode=E_StartMode.MC_RAMPIN) THEN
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
				IF (ABS(_fStartPos-_stCamXY.afPoint[0,1])>cSlavePosDealt) THEN
				   _bCamInError:=TRUE;
				    nErrorID:=30441; 
				   RETURN;
				END_IF
				IF FTS_LTrunc(_stCamXY.afPoint[0,0])<>0 THEN 
					_bCamInError:=TRUE;
				    nErrorID:=30442; 
				    RETURN;
				END_IF
				FOR _nIndex:=0 TO _nPointNum  DO
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_stCamXY.afPoint[_nIndex,0]+_fMasterStartPos;
					stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDy:=_stCamXY.afPoint[_nIndex,1];
				END_FOR
			     // 主轴位置补偿
				FOR _nIndex:=1 TO _nPointNum  DO
					   stSlaveAxis.stPLCTONC.stCamParam.aCamBuffer[_nIndex].fDx:=_stCamXY.afPoint[_nIndex,0]+_fMasterStartPos-_fClibPos;	  
				END_FOR	
				// 动态进入
				IF (eStartMode=E_StartMode.MC_RAMPIN) THEN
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
		stSlaveAxis.stPLCTONC.stCamParam.bCamLoad:=TRUE;
		_bPathCalDone:=TRUE;
   END_IF 
ELSE    //动态更新数据
	A_BufferUpdate();
	
END_IF

