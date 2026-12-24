// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Mover/FTS_MCMoveAbsoluteCA
// === DECLARATION ===
FUNCTION_BLOCK FTS_MCMoveAbsoluteCA
VAR_IN_OUT
	stAxis: ST_Axis;
END_VAR
VAR_INPUT
	bExecute: BOOL;
	bContinuousUpdate: BOOL;
	bCollsionNotValid: BOOL := FALSE;
	fPosition: LREAL;
	fVelocity: LREAL;
	fAcceleration: LREAL;
	fDeceleration: LREAL;
	fJerk: LREAL;
	fGap: LREAL;
	eDirection: E_Direction := 1;
	eBufferMode: E_MCBufferMode := E_MCBufferMode.ABORTING;
	stNextRoadParam: ST_ForKRoadParam;
END_VAR
VAR_OUTPUT
	bDone: BOOL;
	bBusy: BOOL;
	bActive: BOOL;
	bCommandAborted: BOOL;
	bError: BOOL;
	nErrorId: UDINT;
END_VAR
VAR
	_bCollisionChecked: BOOL;
	_bCounterTriger: BOOL := FALSE;
	_bPathSafe: BOOL := FALSE;
	_bSameCycle: BOOL := FALSE;
	_bPathCalDone: BOOL := FALSE;
	/// _bSameVelo         :BOOL:=FALSE;
	/// _bAutoFillIn       :BOOL:=FALSE;
	_bPathCalExecute: BOOL := FALSE;
	_bParamError: BOOL := FALSE;
	_bSegDone: BOOL;
	_bNcStart: BOOL;
	_bTargetDiff: BOOL;
	_bSegOver: BOOL := FALSE;
	_bPreGeneSegDone: BOOL := FALSE;
	_bNegPosStop: BOOL := FALSE;
	///_bStartTime    :BOOL;
	_bDyPathUpdate: BOOL := FALSE;
	_bDyPathCalOk: BOOL := FALSE;
	///03.31
	_bIsGroupMember: BOOL := FALSE;
	_eCommand: E_Command;
	/// _nCollState        :WORD;
	_nStep: INT;
	_nSysType: UINT;
	_nNextRoadID: UINT;
	_nPointNum: UDINT;
	_nPrePointNum: UDINT;
	_nCycleCount: UDINT := 0;
	_nSyncCounter: UDINT := 0;
	///02.24
	_nLastNcCycleCounter: UDINT;
	///02.24
	_nDealtNcCycleCounter: UDINT;
	///02.24
	_nLastCycleCounter: UDINT;
	///02.24
	_nDealtCycleCounter: UDINT;
	/// _nErrorId        : UDINT;
	_fPrePosition: LREAL;
	_fPrePositionTemp: LREAL;
	_fPrePositionTemp1: LREAL;
	_fPostion: LREAL;
	_fTotalTime: LREAL;
	_fPreCurTime: LREAL;
	_fCurrentTime: LREAL;
	_fStartTime: LREAL;
	_fStartVelocity: LREAL;
	_fStartPosition: LREAL;
	_fLastVelocity: LREAL;
	///_nCounter    :INT;
	///_fPostion    :LREAL;
	_fDistance: LREAL;
	_fStartPos: LREAL;
	_fDelat_Pos: LREAL;
	_fDelat_StartPos: LREAL;
	_fSetVelo: LREAL;
	_fSetPos: LREAL;
	_fExpVelo: LREAL;
	_fPosMin: LREAL;
	_fClampLength: LREAL;
	_fGap: LREAL;
	/// 成组组内gap 03.31
	_fGroupInGap: LREAL;
	_fSafePos: LREAL;
	_fDyPathDis1: LREAL;
	_fDyPathDis2: LREAL;
	_fAcc: LREAL;
	_fDec: LREAL;
	_fRealDis: LREAL;
	_fGapSet: LREAL;
	_fLastParam_Pos: LREAL;
	_fLastParam_Vel: LREAL;
	_fLastGap: LREAL;
	_fCuRoadLength: LREAL;
	_fNextRoadLength: LREAL;
	_fNextNewPrePosition: LREAL;
	_fNewPrePosition: LREAL;
	_sMessage: STRING;
	_eGroupType: E_GroupType;
	_eTrackType: E_TrackType;
	_eNextRoadDirection: E_Direction;
	_pPremover: POINTER TO ST_Axis;
	_pNextRoadmover: POINTER TO ST_Axis;
	_stAxisNo: ST_Axis;
	_stPrePathRef: ST_PathRef;
	_stPathPointTemp: ST_Point;
	_stPathNoPoint: ST_Point;
	_stPathRef: ST_PathRef;
	_stNoPathRef: ST_PathRef;
	_stLastCmdExeParam: ST_MCExecuteParam;
	_aNoPath: ARRAY[0..2] OF ST_PathSegment;
	_fbTrig: R_TRIG;
	_fbReTrig: R_TRIG;
	_fbPosTrig: R_TRIG;
	///03.04
	_fbEnbleTrig: F_TRIG;
	///03.04
	_fbPreMoveErrTrig: R_TRIG;
	_fbDyTrig: R_TRIG;
	_fbSynMotion: R_TRIG;
	_fbTon: TON;
	_fbDoneTon: TON;
	_fbWaitTon: TON;
	///03.04
	_fCommandAbortedTon: ton;
	///03.04
	_fErrorTon: ton;
	_fbTraPlanning: FB_TrajectoryPlanning;
	_fNeRoadMoverPos: LREAL;
END_VAR
VAR CONSTANT
	//fNcCycle: REAL := 0.001;
	fPosMin: REAL := 1000;
	///按最大速度计算
	fDealtGap: REAL := 50000;
	fPreSetDis: REAL := 100000;
	tcDoneTime: TIME := TIME#100ms;
	tcWaitTime: TIME := TIME#50ms;
	tcCalcuTime: TIME := TIME#33m20s0ms;
END_VAR

// === IMPLEMENTATION ===
// 前置、后置配置
IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
	IF (stAxis.stAxisStatus.pPremover=0)THEN 
		_pPremover:=ADR(_stAxisNo);
	ELSE
		_pPremover:=stAxis.stAxisStatus.pPremover;
	END_IF
ELSE
	IF (stAxis.stAxisStatus.pAftermover=0)THEN 
		_pPremover:=ADR(_stAxisNo);
	ELSE
		_pPremover:=stAxis.stAxisStatus.pAftermover;
	END_IF
END_IF
// 04.17
(*IF stAxis.stNcTOPLC.nCuRoadID>4 THEN
	_nNextRoadID:=1;
ELSE
	_nNextRoadID:=stAxis.stNcTOPLC.nCuRoadID+1;
END_IF
_eNextRoadDirection:=E_Direction.DIRECTION_NEGATIVE;*)


IF stNextRoadParam.nRoadID<>0 THEN
	_nNextRoadID:=stNextRoadParam.nRoadID;
	IF stNextRoadParam.fEndPosition>stNextRoadParam.fStartPosition  THEN
	    _eNextRoadDirection:=E_Direction.DIRECTION_POSITIVE;
	ELSE
		_eNextRoadDirection:=E_Direction.DIRECTION_NEGATIVE;
	END_IF
END_IF
IF (stAxis.stNcTOPLC.nCuRoadID<>0)THEN
   _fCuRoadLength:=GVL_MC.aRoadRef[stAxis.stNcTOPLC.nCuRoadID].fLength;
  // _fNextRoadLength:=GVL_MC.aRoadRef[_nNextRoadID].fLength;
END_IF
IF _nNextRoadID<>0 THEN
	IF (GVL_MC.aRoadRef[_nNextRoadID].nMoverCounter<>0)THEN
			IF (_eNextRoadDirection=E_Direction.DIRECTION_POSITIVE)THEN
				IF (GVL_MC.aRoadRef[_nNextRoadID].pLastAixs^.stNcTOPLC.nAxisId<>stAxis.stNcTOPLC.nAxisId)THEN
				   _pNextRoadmover:=GVL_MC.aRoadRef[_nNextRoadID].pLastAixs;
				ELSE
					 _pNextRoadmover:=ADR(_stAxisNo);
				 END_IF
			ELSE
				IF (GVL_MC.aRoadRef[_nNextRoadID].pFirstAixs^.stNcTOPLC.nAxisId<>stAxis.stNcTOPLC.nAxisId)THEN
				   _pNextRoadmover:=GVL_MC.aRoadRef[_nNextRoadID].pFirstAixs;
				ELSE
					 _pNextRoadmover:=ADR(_stAxisNo);
				END_IF
			END_IF
	ELSE
		   _pNextRoadmover:=ADR(_stAxisNo);
	END_IF 
	 _fNextRoadLength:=GVL_MC.aRoadRef[_nNextRoadID].fLength;
ELSE
	_pNextRoadmover:=ADR(_stAxisNo);
END_IF
//04.19 
IF _nStep>=10 THEN
	stAxis.stAxisStatus.pNextRoadPremover:=_pNextRoadmover;  //03.26
END_IF
//04.19

//04.17

//指令检测
A_CommandCheck();

//状态
(*IF _bCounterTriger THEN 
	_nCycleCount:=_nCycleCount+1;
END_IF*)
// 02.24增加task事件判断
IF (_nStep <> 0)THEN 
	_nCycleCount := _nCycleCount + 1;
ELSE
	_nCycleCount := 0;
END_IF

_fCurrentTime:=UDINT_TO_LREAL(stAxis.stAxisStatus.nNcCycleCounter)*GVL_MC.rNcCycle;

IF (_pPremover^.stNcTOPLC.nAxisId<>0)THEN 
	IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
		_fRealDis:=_pPremover^.stNcTOPLC.fActPos-stAxis.stNcTOPLC.fActPos;
		IF (_pPremover^.stNcTOPLC.fActPos<stAxis.stNcTOPLC.fActPos)AND(_nSysType=3)THEN
			_fRealDis:=_pPremover^.stNcTOPLC.fActPos+stAxis.stNcTOPLC.fModuloFactor-stAxis.stNcTOPLC.fActPos;
		END_IF
		  
	ELSE
		_fRealDis:=stAxis.stNcTOPLC.fActPos-_pPremover^.stNcTOPLC.fActPos;
		IF (_pPremover^.stNcTOPLC.fActPos>stAxis.stNcTOPLC.fActPos)AND(_nSysType=3)THEN
			_fRealDis:=stAxis.stNcTOPLC.fActPos+stAxis.stNcTOPLC.fModuloFactor-_pPremover^.stNcTOPLC.fActPos;
		END_IF
	END_IF
ELSE
	IF(_pNextRoadmover^.stNcTOPLC.nAxisId<>0)THEN
		IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
			IF (_eNextRoadDirection=E_Direction.DIRECTION_POSITIVE)THEN
				_fRealDis:=_pNextRoadmover^.stNcTOPLC.fActPos+_fCuRoadLength-stAxis.stNcTOPLC.fActPos;
			ELSE
				_fRealDis:=_fCuRoadLength+_fNextRoadLength-_pNextRoadmover^.stNcTOPLC.fActPos-stAxis.stNcTOPLC.fActPos;
			END_IF
		ELSE
			IF (_eNextRoadDirection=E_Direction.DIRECTION_POSITIVE)THEN
				_fRealDis:=_pNextRoadmover^.stNcTOPLC.fActPos+stAxis.stNcTOPLC.fActPos;
			ELSE
				_fRealDis:=_fNextRoadLength-_pNextRoadmover^.stNcTOPLC.fActPos+stAxis.stNcTOPLC.fActPos;
			END_IF
		END_IF
	ELSE
		_fRealDis:=0;
	END_IF
			
END_IF


// 流程控制
CASE _nStep  OF 
	0:
	  
	   IF NOT bExecute THEN 
		   bError:=FALSE;
		   bCommandAborted:=FALSE;
		   bDone:=FALSE;
		   nErrorId:=0;
		   //_bCounterTriger:=FALSE;
		   _fLastParam_Pos:=0;
           _fLastParam_Vel:=0;
		   _fLastGap:=0;
		   _eCommand:=E_Command.COMMAND_IDLE;
	   
	   END_IF
	 
	   RETURN;
	  
    5:   (***********initialization*******************)
	      
	     A_Init();
	     bBusy:=TRUE;
	     bError:=FALSE;
	     bCommandAborted:=FALSE;
		 bActive:=FALSE;
	     nErrorID:=0;
	     bDone:=FALSE;
		 A_ParamCheck();
		 //03.25 指令打断缓冲
		 IF (stAxis.stPLCTONC.eCommand<>E_Command.COMMAND_ABSOLUTE)THEN
			 IF NOT stAxis.stPLCTONC.bNcStart THEN
				 _nStep:= 10;
			 END_IF
		 ELSE
			 stAxis.stPLCTONC.bNcStart:=FALSE;
		     _nStep:= 10;
		 END_IF
		// stAxis.stPLCTONC.bNcStart:=FALSE;
		 //_nStep:= 10;
		 IF _bParamError  THEN 
			 _nStep:= 100;
			 _bParamError:=FALSE;
		 END_IF
		 
    10:  (*************Path generation****************)
	     bActive:=TRUE;
	     A_PathPreGeneration();
		 stAxis.stAxisStatus.bDiscreteMotion:=TRUE;
		 stAxis.stAxisStatus.bContinuousMotion:=FALSE;
		 stAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
		 stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_ABSOLUTE;
		 _eCommand:=stAxis.stPLCTONC.eCommand;
		 
		// _bCollisionChecked:=FALSE;
		 IF _bPreGeneSegDone THEN 
				 stAxis.stPLCTONC.bNcEnable:=TRUE;
		         stAxis.stPLCTONC.bNcStart:=TRUE;
				 //stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_ABSOLUTE;
				// _eCommand:=stAxis.stPLCTONC.eCommand;
				 stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_TSHAPED;
	             stAxis.stAxisStatus.bMoving:=TRUE;
				 _bCollisionChecked:=FALSE;
			     _bPreGeneSegDone:=FALSE;
				 _bSegOver:=FALSE;
				 IF(_fLastVelocity>_fSetVelo)AND NOT bCollsionNotValid THEN 
					 stAxis.stPLCTONC.bCmdDceUpdate:=TRUE;
				 END_IF
				 _nStep:= _nStep+10;
	             stAxis.stPLCTONC.bEndPosCalDone:=TRUE;    //04.02
				 IF GVL_MC.cDebug  THEN   //04.17
					_sMessage:=FC_StrContact(stAxis,'abs generate path');
					 ADSLOGSTR(ADSLOG_MSGTYPE_HINT, _sMessage, '');
				 END_IF
		 END_IF
		 IF _bSegOver THEN      //防碰撞停止
			_bCollisionChecked:=TRUE;
		 END_IF
		 IF _bSegDone THEN     //当前位置和目标位置一致
			_nStep:=40;
			bBusy:=FALSE;
			bActive:=FALSE;
			bDone:=TRUE;
			_bSegDone:=FALSE;
			stAxis.stAxisStatus.bDiscreteMotion:=FALSE;
			_bCollisionChecked:=FALSE;
			stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
			_eCommand:=E_Command.COMMAND_IDLE;
			RETURN;
		END_IF
		
		IF _bNegPosStop THEN 
			_nStep:= 50;
			_bNegPosStop:=FALSE;
			
		END_IF
		IF _bParamError  THEN 
			 _nStep:= 100;
			 _bParamError:=FALSE;
		END_IF
		
	20:
		 _nStep:= 30;
		  //自动计算nc task和规划task 02.24
		 _nDealtCycleCounter:=_nCycleCount-_nLastCycleCounter;
		 _nDealtNcCycleCounter:=stAxis.stAxisStatus.nNcCycleCounter_WP-_nLastNcCycleCounter;
		 IF (_nDealtCycleCounter< _nDealtNcCycleCounter)THEN
			  stAxis.stPLCTONC.bNcStart:=FALSE;     //12.27
		 END_IF
		 stAxis.stPLCTONC.bEndPosCalDone:=FALSE;    //04.02
	30: 
	    
	    stAxis.stPLCTONC.bNcStart:=FALSE;
		stAxis.stPLCTONC.bCmdDceUpdate:=FALSE;
	
	    IF (stAxis.stNcTOPLC.nAxisState=2)AND (stAxis.stAxisStatus.nNcCycleCounter=0)  THEN   
			
			IF (ABS(FTS_LTrunc(stAxis.stNcTOPLC.fActPos)- FTS_LTrunc(fPosition))>1) THEN  //03.05
				_bTargetDiff:=TRUE;
			END_IF
			IF _bTargetDiff   THEN        // target position have mover 
			    _nStep:=10;
				stAxis.stPLCTONC.bNcStart:=FALSE;
			    stAxis.stPLCTONC.bNcEnable:=FALSE;
			ELSE 
				bDone:=TRUE;
				bBusy:=FALSE;
	            bError:=FALSE;
	            bCommandAborted:=FALSE;
	            nErrorID:=0;
			    bActive:=FALSE;
			    stAxis.stPLCTONC.bNcStart:=FALSE;
			    stAxis.stPLCTONC.bNcEnable:=FALSE;
				
				IF bExecute THEN 
					_nStep:= 0;
		            _nCycleCount:=0;
		            stAxis.stAxisStatus.bMoving:=FALSE;
					stAxis.stAxisStatus.bDiscreteMotion:=FALSE;
		            stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
					
		            stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
					_bCollisionChecked:=FALSE;
				ELSE
					_nStep:= _nStep+10;
				END_IF
			END_IF
			
		END_IF
      
		IF NOT bCollsionNotValid AND (stAxis.stNcTOPLC.nAxisState<>2)THEN
			IF (_pPremover^.stNcTOPLC.nAxisId<>0)THEN
			     A_PathUpdateCheck(); 
			ELSE
				IF(_pNextRoadmover^.stNcTOPLC.nAxisId<>0)THEN
			        A_NextPathUpdateCheck();
				ELSE
					_fDyPathDis1:=20;
				END_IF
			END_IF
            _fbDyTrig(CLK:=(_fDyPathDis1>10)AND(_fStartTime<=0.02)AND(stAxis.stPLCTONC.stEndPosition.fPosition<>_fSetPos) , Q=> ); 
			IF _fbDyTrig.Q THEN 
					_nStep:=10;
					_fbDyTrig(CLK:=FALSE , Q=> );
					//_sMessage:=CONCAT(DWORD_TO_STRING(stAxis.stNcTOPLC.nAxisId),'abs dy PathUpdate');
					//ADSLOGSTR(ADSLOG_MSGTYPE_HINT, _sMessage, 'abs dy PathUpdate');
			END_IF
			
		END_IF 
		
		
	40:
       //_fbDoneTon(IN:=TRUE, PT:=tcDoneTime , Q=> , ET=> );
       //IF _fbDoneTon.Q THEN
		 bDone:=FALSE;
		 _fbDoneTon(IN:=FALSE, PT:=tcDoneTime , Q=> , ET=> );
		 _nStep:=0;
		// _bCounterTriger:=FALSE;
		 _nCycleCount:=0;
		 _fLastParam_Pos:=0;
         _fLastParam_Vel:=0;
		 _fLastGap:=0;
		  stAxis.stAxisStatus.bDiscreteMotion:=FALSE;
		  stAxis.stAxisStatus.bMoving:=FALSE;
		  stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
		  _eCommand:=E_Command.COMMAND_IDLE;
		  stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
		  _bCollisionChecked:=FALSE;
		  stAxis.stAxisStatus.pNextRoadPremover:=ADR(_stAxisNo);  //04.20
	 //  END_IF	

    // 01/10 新增更新位置计算小于当前位置停止处理
    50:   
	     A_StopPathGerenation();
		 stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_ABSOLUTE;
		 _eCommand:=stAxis.stPLCTONC.eCommand;
		 stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_TSHAPED;
	     stAxis.stPLCTONC.bNcStart:=TRUE;
		 stAxis.stAxisStatus.bStoppingFlag:=TRUE;     
	     _nStep:=_nStep+10;
    60:
	     IF (stAxis.stNcTOPLC.nAxisState=2)THEN
	        _nStep:=10; 
		    stAxis.stPLCTONC.bNcStart:=FALSE;
		    stAxis.stAxisStatus.bStoppingFlag:=FALSE;  
	     END_IF 
	//   01/10 新增更新位置计算小于当前位置停止处理
    
    70:   //去使能

		IF (stAxis.stAxisStatus.nNcCycleCounter<>0)THEN   //08.08
			A_StopPathGerenation();
	        stAxis.stPLCTONC.bNcStart:=TRUE;
			stAxis.stAxisStatus.bStoppingFlag:=TRUE;   //03.04
	        _nStep:=_nStep+10;   
		ELSE     //补位状态
			
			  _nStep:=90;   
		END_IF
    80:
	
	    IF (stAxis.stNcTOPLC.nAxisState=2)THEN
	       _nStep:=90; 
		   stAxis.stPLCTONC.bNcStart:=FALSE;
	
		   stAxis.stAxisStatus.bStoppingFlag:=FALSE;    //03.04
		   
	     END_IF 
		
	90:
	     //_fbDoneTon(IN:=TRUE, PT:=tcDoneTime , Q=> , ET=> );
        // IF _fbDoneTon.Q THEN
		     bCommandAborted:=TRUE;
			 bBusy:=FALSE;
	         bActive:=FALSE;
			 bDone:=FALSE;
			 _fbDoneTon(IN:=FALSE, PT:=tcDoneTime , Q=> , ET=> );
			
			  _nStep:=0;
			//_bCounterTriger :=FALSE;
			 _nCycleCount:=0;
			 _stPathRef.bCalculateDone:=FALSE;
			 
			 _bPathCalDone:=FALSE;
			 _bTargetDiff:=FALSE;
			 _fLastParam_Pos:=0;
             _fLastParam_Vel:=0;
			 _fLastGap:=0;
			 _bCollisionChecked:=FALSE;
			  stAxis.stAxisStatus.bDiscreteMotion:=FALSE;
			  stAxis.stAxisStatus.bMoving:=FALSE;
			  stAxis.stPLCTONC.bNcEnable:=FALSE;
			  stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
			  stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
			  _eCommand:=E_Command.COMMAND_IDLE;
			  stAxis.stPLCTONC.bEndPosCalDone:=FALSE;    //04.02
	     //END_IF	 
	
    100: (************error handle***********)
        bBusy:=FALSE;
	    bError:=TRUE;
	    bActive:=FALSE;
	    bDone:=FALSE;
	    bCommandAborted:=FALSE;
	    stAxis.stAxisStatus.bError:=TRUE;
		stAxis.stAxisStatus.nErrorId:=nErrorID;
	    stAxis.stAxisStatus.bMoving:=FALSE;
	    _bNcStart:=FALSE;
		stAxis.stPLCTONC.bNcStart:=FALSE;
		stAxis.stPLCTONC.bNcEnable:=FALSE;
		stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
		
		stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
		stAxis.stAxisStatus.bDiscreteMotion:=FALSE;
	    _nStep:=0;
		_fLastParam_Pos:=0;
        _fLastParam_Vel:=0;
		_fLastGap:=0;
        _bCollisionChecked:=FALSE;
		stAxis.stAxisStatus.bStoppingFlag:=FALSE;
		_nCycleCount:=0;
		stAxis.stPLCTONC.bEndPosCalDone:=FALSE;    //04.02
		stAxis.stAxisStatus.pNextRoadPremover:=ADR(_stAxisNo);
		(************command aborted***********)  //03.04
    110:
	    bCommandAborted:=TRUE;
		bBusy:=FALSE;
		bDone:=FALSE;
		bActive:=FALSE;
		_nStep:=0; 
		_stPathRef.aExecutablePath:=_aNoPath;
		_bSegOver:=FALSE;
		_nCycleCount:=0;
		stAxis.stAxisStatus.bMoving:=FALSE;
		_bTargetDiff:=FALSE;
		_fLastParam_Pos:=0;
		_fLastParam_Vel:=0;
		_fLastGap:=0;
		//stAxis.stAxisStatus.bDiscreteMotion:=FALSE;
		_bCollisionChecked:=FALSE;
	    stAxis.stPLCTONC.bEndPosCalDone:=FALSE;    //04.02
		stAxis.stAxisStatus.pNextRoadPremover:=ADR(_stAxisNo);  //04.20 
END_CASE

A_UpstateStatus();



