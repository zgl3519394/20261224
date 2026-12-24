// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Standard/FTS_MCMoveVelocity_Std
// === DECLARATION ===
FUNCTION_BLOCK FTS_MCMoveVelocity_Std
VAR_IN_OUT
	stAxis: ST_Axis;
END_VAR
VAR_INPUT
	bExecute: BOOL;
	fVelocity: LREAL;
	fAcceleration: LREAL;
	fDeceleration: LREAL;
	fJerk: LREAL;
	eDirection: E_Direction;
END_VAR
VAR_OUTPUT
	bInVelocity: BOOL;
	bActive: BOOL;
	bBusy: BOOL;
	bCommandAborted: BOOL;
	bError: BOOL;
	nErrorID: UDINT;
END_VAR
VAR
	_bNcStart: BOOL;
	_bSegDone: BOOL;
	_bPathCalDone: BOOL := FALSE;
	_bParamError: BOOL := FALSE;
	_nStep: INT;
	_nCycleCount: UDINT := 0;
	///02.24
	_nLastNcCycleCounter: UDINT;
	///02.24
	_nDealtNcCycleCounter: UDINT;
	///02.24
	_nLastCycleCounter: UDINT;
	///02.24
	_nDealtCycleCounter: UDINT;
	_fPostion: LREAL;
	_fDec: LREAL;
	_fDistance: LREAL;
	_fGap: LREAL;
	_fClampLength: LREAL;
	_fAcc: LREAL;
	_fPrePosition: LREAL;
	_fSetVelo: LREAL;
	_fSSshaped_Postion: LREAL;
	_fA_max: LREAL;
	_fA_Lim: LREAL;
	_fJ_max: LREAL;
	_fVmin_Cal: LREAL;
	_fV_max: LREAL;
	_fTj: LREAL;
	_fTd: LREAL;
	_eCommand: E_Command;
	_pPremover: POINTER TO ST_Axis;
	_stTimeInfo: ST_TimeRef;
	_stPathRef: ST_PathRef;
	_stNoPathRef: ST_PathRef;
	_stAxisNo: ST_Axis;
	_fbTrig: R_TRIG;
	///03.04
	_fbEnbleTrig: F_TRIG;
	_fbDoneTon: TON;
	_fbWaitTon: TON;
	_fbTraPlanning: FB_TrajectoryPlanning;
END_VAR
VAR CONSTANT
	//fNcCycle: REAL := 0.001;
	tcDoneTime: TIME := TIME#100ms;
	tcWaitTime: TIME := TIME#500ms;
	tcCalcuTime: TIME := TIME#33m20s0ms;
	fPositivePosSet: LREAL := 500000000;
	fNegativePosSet: LREAL := -500000000;
	fGapSet: LREAL := 100000;
END_VAR

// === IMPLEMENTATION ===
//A_MeasureIn();

A_CommandCheck();

// 02.24增加task事件判断
IF (_nStep<>0)THEN 
	_nCycleCount:=_nCycleCount+1;
ELSE
	_nCycleCount:=0;
END_IF

CASE _nStep OF 
	0:
	    
	    IF NOT bExecute THEN 
		   bError:=FALSE;
		   nErrorId:=0;
		   bInVelocity:=FALSE;
		   bCommandAborted:=FALSE;
		    _eCommand:=E_Command.COMMAND_IDLE;
	   END_IF   
	   RETURN;
	10:
	    bBusy:=TRUE;
	    bError:=FALSE;
	    bCommandAborted:=FALSE;
	    nErrorID:=0;
		bActive:=FALSE;
		bInVelocity:=FALSE;
		//stAxis.stPLCTONC.bNcStart:=FALSE;
		 A_ParamCheck();
		 IF (stAxis.stPLCTONC.eCommand<>E_Command.COMMAND_MOVEVELOCITY)THEN
			 IF NOT stAxis.stPLCTONC.bNcStart THEN
				 _nStep:= 20;
			 END_IF
		 ELSE
			 stAxis.stPLCTONC.bNcStart:=FALSE;
		     _nStep:= 20;
		 END_IF
        //_nStep:=10+_nStep;
	    IF _bParamError  THEN 
			 _nStep:= 100;
			 _bParamError:=FALSE;
		END_IF
		
	20:  //calculate path 
	    bActive:=TRUE;
	    A_CalcutaPath();

		stAxis.stAxisStatus.bContinuousMotion:=TRUE;
		stAxis.stAxisStatus.bDiscreteMotion:=FALSE;
		stAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
		stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_MOVEVELOCITY;
		_eCommand:=stAxis.stPLCTONC.eCommand;
		IF _bPathCalDone THEN
			stAxis.stPLCTONC.bNcEnable:=TRUE;
		    stAxis.stPLCTONC.bNcStart:=TRUE;
		   // stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_MOVEVELOCITY;
			IF (fJerk=0) THEN
				stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_TSHAPED;
			ELSE
				stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_SSHAPED;
		    END_IF
		    stAxis.stAxisStatus.bConstantVelocity:=TRUE;
			
			_nStep:=25;
			_bPathCalDone:=FALSE;
		END_IF
		IF _bSegDone THEN 
			_nStep:=0;
			 bBusy:=FALSE;
	         bActive:=FALSE;
			 bInVelocity:=TRUE;
			 _bSegDone:=FALSE;
			
			stAxis.stAxisStatus.bContinuousMotion:=FALSE;
			stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
			_eCommand:=E_Command.COMMAND_IDLE;
			RETURN;
		END_IF
	25:
	    _nStep:=30;
		//stAxis.stPLCTONC.bNcStart:=FALSE;
		 //自动计算nc task和规划task 02.24
		 _nDealtCycleCounter:=_nCycleCount-_nLastCycleCounter;
		 _nDealtNcCycleCounter:=stAxis.stAxisStatus.nNcCycleCounter_WP-_nLastNcCycleCounter;
		 IF (_nDealtCycleCounter< _nDealtNcCycleCounter)THEN
			  stAxis.stPLCTONC.bNcStart:=FALSE;     //12.27
		 END_IF
    30:
         stAxis.stPLCTONC.bNcStart:=FALSE;
	    IF (stAxis.stPLCTONC.stStartPosition.fVelocity<stAxis.stPLCTONC.fTargetVelocity )THEN
               IF (stAxis.stNcTOPLC.fActVelo>=_fSetVelo)THEN 
		              bInVelocity:=TRUE;
				END_IF
		ELSE
			  IF (stAxis.stNcTOPLC.fActVelo<=_fSetVelo)THEN 
		              bInVelocity:=TRUE;
			  END_IF
	    END_IF
		IF (stAxis.stNcTOPLC.nAxisState=2)THEN
	       _nStep:=0; 
		  
		   bCommandAborted:=FALSE;
           bBusy:=FALSE;
	       bActive:=FALSE;
           bInVelocity:=FALSE;
		   stAxis.stAxisStatus.bConstantVelocity:=FALSE;
		   //stAxis.stAxisStatus.eMotionState:=E_MCAxisStates.MC_AXISSTATE_STANDSTILL;
		   stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
		   _eCommand:=E_Command.COMMAND_IDLE;
		   stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
		   stAxis.stPLCTONC.bNcStart:=FALSE;
		   stAxis.stPLCTONC.bNcEnable:=FALSE;
           stAxis.stAxisStatus.bContinuousMotion:=FALSE;
	    END_IF
       
    
    //  disEnable     
    40:
	    IF (stAxis.stAxisStatus.nNcCycleCounter<>0)THEN
			A_StopPathGeneration();
			 stAxis.stPLCTONC.bNcStart:=TRUE;
			_nStep:=_nStep+10;
	    ELSE
		   
		   _nStep:=60;
		END_IF 
	   
    50:
	    IF (stAxis.stNcTOPLC.nAxisState=2)THEN
	       _nStep:=_nStep+10; 
		   stAxis.stPLCTONC.bNcStart:=FALSE;
         
        END_IF
	60:
    	
	   // _fbDoneTon(IN:=TRUE, PT:=tcDoneTime , Q=> , ET=> );
       // IF _fbDoneTon.Q THEN
			
			 _fbDoneTon(IN:=FALSE, PT:=tcDoneTime , Q=> , ET=> );
			  _nStep:=0;
			   bCommandAborted:=TRUE;
               bInVelocity:=FALSE;
		       bBusy:=FALSE;
		       bActive:=FALSE;
		    
			  stAxis.stAxisStatus.bConstantVelocity:=FALSE;
			  stAxis.stAxisStatus.bContinuousMotion:=FALSE;
			  stAxis.stPLCTONC.bNcEnable:=FALSE;
			  stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
			  stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
			  _eCommand:=E_Command.COMMAND_IDLE;
	    // END_IF	 
		
    100: (************error handle***********)
         bBusy:=FALSE;
	     bError:=TRUE;
	     bInVelocity:=FALSE;
		 bActive:=FALSE;
	     bCommandAborted:=FALSE;
	     stAxis.stAxisStatus.bError:=TRUE;
		 stAxis.stAxisStatus.nErrorId:=nErrorId;
	     _nStep:=0;
		 stAxis.stPLCTONC.bNcStart:=FALSE;
		 stAxis.stPLCTONC.bNcEnable:=FALSE;
		 stAxis.stAxisStatus.bConstantVelocity:=FALSE;
		 stAxis.stAxisStatus.bContinuousMotion:=FALSE;
		
		 stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
	     stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
		 
	110:
	     bCommandAborted:=TRUE;
	     bBusy:=FALSE;
	     bInVelocity:=FALSE;
	     bActive:=FALSE;
	     _nStep:=0; 
	     stAxis.stAxisStatus.bConstantVelocity:=FALSE;
	     

END_CASE


A_UpstateStatus();


