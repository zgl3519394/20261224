// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Standard/FTS_MCMoveAbsolute_Std
// === DECLARATION ===
FUNCTION_BLOCK FTS_MCMoveAbsolute_Std
VAR_IN_OUT
	stAxis: ST_Axis;
END_VAR
VAR_INPUT
	bExecute: BOOL;
	fPosition: LREAL;
	fVelocity: LREAL;
	fAcceleration: LREAL;
	fDeceleration: LREAL;
	fJerk: LREAL;
	///BufferMode            : MC_BUFFER_MODE := mcAborting;
	eDirection: E_Direction := 1;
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
	_bSameVelo: BOOL := FALSE;
	_bAutoFillIn: BOOL := FALSE;
	_bPathCalExecute: BOOL := FALSE;
	_bNcStart: BOOL;
	_bTargetDiff: BOOL;
	_bSegOver: BOOL := FALSE;
	_bPreGeneSegDone: BOOL := FALSE;
	///_bStartTime    :BOOL;
	_bDyPathUpdate: BOOL := FALSE;
	_bDyPathCalOk: BOOL := FALSE;
	_bParamError: BOOL := FALSE;
	_nStep: INT;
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
	_fSafePos: LREAL;
	_fDyPathDis1: LREAL;
	_fDyPathDis2: LREAL;
	_fAcc: LREAL;
	_fDec: LREAL;
	_fRealDis: LREAL;
	_fGapSet: LREAL;
	_fSSshaped_Postion: LREAL;
	_fA_max: LREAL;
	_fA_Lim: LREAL;
	_fJ_max: LREAL;
	_fVmin_Cal: LREAL;
	_fV_max: LREAL;
	_fTj: LREAL;
	_fTd: LREAL;
	_sMessage: STRING;
	_eCommand: E_Command := E_Command.COMMAND_IDLE;
	_pPremover: POINTER TO ST_Axis;
	_stAxisNo: ST_Axis;
	_stPrePathRef: ST_PathRef;
	_stPathPointTemp: ST_Point;
	_stPathNoPoint: ST_Point;
	_stPathRef: ST_PathRef;
	_stNoPathRef: ST_PathRef;
	_aNoPath: ARRAY[0..2] OF ST_PathSegment;
	_fbTrig: R_TRIG;
	_fbReTrig: R_TRIG;
	_fbPosTrig: R_TRIG;
	///03.04
	_fbEnbleTrig: F_TRIG;
	_fbDyTrig: R_TRIG;
	_fbSynMotion: R_TRIG;
	_fbTon: TON;
	_fbDoneTon: TON;
	_fbWaitTon: TON;
	_fbTraPlanning: FB_TrajectoryPlanning;
END_VAR
VAR CONSTANT
	//fNcCycle: REAL := 0.001;
	fPosMin: REAL := 1000;
	fDealtGap: REAL := 10000;
	fPreSetDis: REAL := 100000;
	tcDoneTime: TIME := TIME#100ms;
	tcWaitTime: TIME := TIME#50ms;
	tcCalcuTime: TIME := TIME#33m20s0ms;
END_VAR

// === IMPLEMENTATION ===
//A_MeasureIn();
//指令检测
A_CommandCheck();

//状态
(*IF _bCounterTriger THEN 
	_nCycleCount:=_nCycleCount+1;
END_IF*)

// 02.24增加task事件判断
IF (_nStep<>0)THEN 
	_nCycleCount:=_nCycleCount+1;
ELSE
	_nCycleCount:=0;
END_IF
_fCurrentTime:=UDINT_TO_LREAL(stAxis.stAxisStatus.nNcCycleCounter)*GVL_MC.rExNcCycle;   

// 流程控制
CASE _nStep  OF 
	0:
	  
	   IF NOT bExecute THEN 
		   bError:=FALSE;
		   nErrorId:=0;
		  // _bCounterTriger:=FALSE;
		   bDone:=FALSE;
		   bCommandAborted:=FALSE;
		   _eCommand:=E_Command.COMMAND_IDLE;
		   IF (stAxis.stPLCTONC.eCommand=E_Command.COMMAND_IDLE)THEN  //06.20
			   IF stAxis.stPLCTONC.bNcStart THEN
				   stAxis.stPLCTONC.bNcStart:=FALSE;
			   END_IF
		   END_IF
	   END_IF
	   
	   RETURN;
	  
    5:   (***********initialization*******************)
	      
	     A_Init();
	     bBusy:=TRUE;
	     bError:=FALSE;
	     bCommandAborted:=FALSE;
	     nErrorID:=0;
	     bDone:=FALSE;
		 bActive:=false;
	     A_ParamCheck();
		 IF (stAxis.stPLCTONC.eCommand<>E_Command.COMMAND_ABSOLUTE)THEN
			 IF NOT stAxis.stPLCTONC.bNcStart THEN
				 _nStep:= 10;
			 END_IF
		 ELSE
			 stAxis.stPLCTONC.bNcStart:=FALSE;
		     _nStep:= 10;
		 END_IF
		 //stAxis.stPLCTONC.bNcStart:=FALSE;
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
		 _eCommand:=E_Command.COMMAND_ABSOLUTE;
		 IF _bPreGeneSegDone THEN 
				 stAxis.stPLCTONC.bNcEnable:=TRUE;
		         stAxis.stPLCTONC.bNcStart:=TRUE;
				 //stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_ABSOLUTE;
				 //_eCommand:=E_Command.COMMAND_ABSOLUTE;
				 IF (fJerk=0) THEN
					 stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_TSHAPED;
				 ELSE
					  stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_SSHAPED;
				 END_IF
	             stAxis.stAxisStatus.bMoving:=TRUE;
				
			     _bPreGeneSegDone:=FALSE;
				 _bSegOver:=FALSE;
				 _nStep:= _nStep+10;	
		 END_IF
		 IF _bSegOver THEN      //07.22
			_nStep:=0;
			bBusy:=FALSE;
			bActive:=FALSE;
			bDone:=TRUE;
			_bSegOver:=FALSE;
			
			stAxis.stAxisStatus.bDiscreteMotion:=FALSE;
			stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
			_eCommand:=E_Command.COMMAND_IDLE;
			RETURN;
		 END_IF
		 
	20:
	
		 _nStep:= 30;
		// stAxis.stPLCTONC.bNcStart:=FALSE;
		  //自动计算nc task和规划task 02.24
		 _nDealtCycleCounter:=_nCycleCount-_nLastCycleCounter;
		 _nDealtNcCycleCounter:=stAxis.stAxisStatus.nNcCycleCounter_WP-_nLastNcCycleCounter;
		 IF (_nDealtCycleCounter< _nDealtNcCycleCounter)THEN
			  stAxis.stPLCTONC.bNcStart:=FALSE;     //12.27
		 END_IF
	30: 
	    stAxis.stPLCTONC.bNcStart:=FALSE;
		
	    IF (stAxis.stNcTOPLC.nAxisState=2)AND (stAxis.stAxisStatus.nNcCycleCounter=0)  THEN   
			    bDone:=TRUE;
				bBusy:=FALSE;
	            bError:=FALSE;
				bActive:=FALSE;
	            bCommandAborted:=FALSE;
	            nErrorID:=0;
				IF bExecute THEN 
					_nStep:= 0;
					//_bCounterTriger:=FALSE;
		            _nCycleCount:=0;
		            stAxis.stAxisStatus.bMoving:=FALSE;
					stAxis.stAxisStatus.bDiscreteMotion:=FALSE;
		            
		            stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
					_eCommand:=E_Command.COMMAND_IDLE;
		            stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
				ELSE
					_nStep:= _nStep+10;
				END_IF
			    
			    stAxis.stPLCTONC.bNcStart:=FALSE;
			    stAxis.stPLCTONC.bNcEnable:=FALSE;
				 _fbDoneTon(IN:=FALSE, PT:=tcDoneTime , Q=> , ET=> );	
		END_IF
     
	40:
       //_fbDoneTon(IN:=TRUE, PT:=tcDoneTime , Q=> , ET=> );
      // IF _fbDoneTon.Q THEN
		   bDone:=FALSE;
		  _fbDoneTon(IN:=FALSE, PT:=tcDoneTime , Q=> , ET=> );
		  _nStep:=0;
		 // _bCounterTriger:=FALSE;
		  _nCycleCount:=0;
		  stAxis.stAxisStatus.bMoving:=FALSE;
		  stAxis.stAxisStatus.bDiscreteMotion:=FALSE;
		  stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
		  _eCommand:=E_Command.COMMAND_IDLE;
		  
		  stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
		 
	   //END_IF	 
    
    50:   //去使能

		IF (stAxis.stAxisStatus.nNcCycleCounter<>0)THEN   //08.08
			A_StopPathGerenation();
	       
	        stAxis.stPLCTONC.bNcStart:=TRUE;
	       _nStep:=_nStep+10;
		ELSE
			
			  _nStep:=70;
		END_IF
    60:
	
	    IF (stAxis.stNcTOPLC.nAxisState=2)THEN
	       _nStep:=70; 
		   stAxis.stPLCTONC.bNcStart:=FALSE;
		   
	     END_IF 
		
	70:
	    // _fbDoneTon(IN:=TRUE, PT:=tcDoneTime , Q=> , ET=> );
       //  IF _fbDoneTon.Q THEN
			 bCommandAborted:=TRUE;
			 bBusy:=FALSE;
	         bActive:=FALSE;
			 bDone:=FALSE;
			 
			 _fbDoneTon(IN:=FALSE, PT:=tcDoneTime , Q=> , ET=> );
			
			  _nStep:=0;
			 //_bCounterTriger:=FALSE;
			 _nCycleCount:=0;
			 _stPathRef.bCalculateDone:=FALSE;
			 
			 _bPathCalDone:=FALSE;
			 _bTargetDiff:=FALSE;
			  //stAxis.stAxisStatus.eMotionState:=E_MCAxisStates.MC_AXISSTATE_STANDSTILL;
			  stAxis.stAxisStatus.bMoving:=FALSE;
			  stAxis.stPLCTONC.bNcEnable:=FALSE;
			  stAxis.stAxisStatus.bDiscreteMotion:=FALSE;
			  stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
			  stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
			  _eCommand:=E_Command.COMMAND_IDLE;
			 
	    // END_IF	 
	
    100: (************error handle***********)
        bBusy:=FALSE;
	    bError:=TRUE;
	    bActive:=FALSE;
	    bDone:=FALSE;
	    bCommandAborted:=FALSE;
	    stAxis.stAxisStatus.bError:=TRUE;
		stAxis.stAxisStatus.nErrorId:=nErrorID;
	    stAxis.stAxisStatus.bMoving:=FALSE;
	    //stAxis.stAxisStatus.bStandStill:=FALSE;
		stAxis.stAxisStatus.bDiscreteMotion:=FALSE;
		stAxis.stPLCTONC.bNcStart:=FALSE;
		stAxis.stPLCTONC.bNcEnable:=FALSE;
		stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
		_eCommand:=E_Command.COMMAND_IDLE;
		stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
	    _nStep:=0;
	    _nCycleCount:=0;
    110:(************command aborted***********)  //03.04
	    bCommandAborted:=TRUE;
		bBusy:=FALSE;
		bDone:=FALSE;
		bActive:=FALSE;
		_nStep:=0; 
		_stPathRef.aExecutablePath:=_aNoPath;
		//_bCounterTriger:=FALSE;
		_nCycleCount:=0;
		stAxis.stAxisStatus.bMoving:=FALSE;
		
END_CASE

A_UpstateStatus();


