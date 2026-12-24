// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Standard/FTS_MCJog_Std
// === DECLARATION ===
FUNCTION_BLOCK FTS_MCJog_Std
VAR_IN_OUT
	stAxis: ST_Axis;
END_VAR
VAR_INPUT
	bJogForward: BOOL;
	bJogBackward: BOOL;
	///Mode         : E_JogMode;
	fPosition: LREAL;
	fVelocity: LREAL;
	fAcceleration: LREAL;
	fDeceleration: LREAL;
	fJerk: LREAL;
END_VAR
VAR_OUTPUT
	bDone: BOOL;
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
	_fAcc: LREAL;
	_fDistance: LREAL;
	_fGap: LREAL;
	_fClampLength: LREAL;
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
	_stAxisNo: ST_Axis;
	_stTimeInfo: ST_TimeRef;
	_stPathRef: ST_PathRef;
	_stNoPathRef: ST_PathRef;
	_fbDoneTon: TON;
	_fbWaitTon: TON;
	///03.04
	_fbEnbleTrig: F_TRIG;
	_fbTraPlanning: FB_TrajectoryPlanning;
END_VAR
VAR CONSTANT
	tcDoneTime: TIME := TIME#100MS;
	fPositivePosSet: LREAL := 500000000;
	fNegativePosSet: LREAL := -500000000;
END_VAR

// === IMPLEMENTATION ===
A_MeasureIn();

A_CommandCheck();

// 02.24增加task事件判断
IF (_nStep<>0)THEN 
	_nCycleCount:=_nCycleCount+1;
ELSE
	_nCycleCount:=0;
END_IF


CASE _nStep OF 
	0:
	    IF (NOT bJogForward) AND (NOT bJogBackward)  THEN 
            _eCommand:=E_Command.COMMAND_IDLE;
		    _bPathCalDone:=FALSE;
			bError:=FALSE;
			nErrorID:=0;
			bDone:=FALSE;
			bCommandAborted:=FALSE;
		END_IF 
	    RETURN ;
		
	10:  //calculate path 
	    bBusy:=TRUE;
	    bError:=FALSE;
	    bCommandAborted:=FALSE;
	    nErrorID:=0;
	    bDone:=FALSE;
		A_ParamCheck();
		IF (stAxis.stPLCTONC.eCommand<>E_Command.COMMAND_JOGFORWARD)AND (stAxis.stPLCTONC.eCommand<>E_Command.COMMAND_JOGBACKWARD)THEN
			 IF NOT stAxis.stPLCTONC.bNcStart THEN
				 _nStep:= 20;
			 END_IF
		ELSE
			 stAxis.stPLCTONC.bNcStart:=FALSE;
		     _nStep:= 20;
		END_IF
		//stAxis.stPLCTONC.bNcStart:=FALSE;
		//_nStep:=_nStep+10;
		IF _bParamError  THEN 
			 _nStep:= 100;
			 _bParamError:=FALSE;
		END_IF
		
	20:
	    A_CalcutaPath();
		stAxis.stAxisStatus.bDiscreteMotion:=TRUE;
		stAxis.stAxisStatus.bContinuousMotion:=FALSE;
		stAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
		IF _bPathCalDone THEN
			_nStep:=25;
			_bPathCalDone:=FALSE;
			stAxis.stPLCTONC.bNcEnable:=TRUE;
		    stAxis.stPLCTONC.bNcStart:=TRUE;
            stAxis.stPLCTONC.eCommand:=_eCommand;
			IF (fJerk=0) THEN
				stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_TSHAPED;
			ELSE
				stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_SSHAPED;
			END_IF
			stAxis.stAxisStatus.bMoving:=TRUE;
		END_IF
		IF _bSegDone THEN 
			 bDone:=TRUE;
			_nStep:=0;
			_bSegDone:=FALSE;
			stAxis.stAxisStatus.bDiscreteMotion:=FALSE;
		    stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
			//_eCommand:=E_Command.COMMAND_IDLE;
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
       IF (_eCommand=E_Command.COMMAND_JOGFORWARD) THEN 
		   IF NOT bJogForward  THEN 
			   _nStep:=_nStep+10;
		   END_IF
		   IF (stAxis.stNcTOPLC.nAxisState=2) THEN
			   _nStep:=0;
			   
			   stAxis.stPLCTONC.bNcStart:=FALSE;
			   stAxis.stPLCTONC.bNcEnable:=FALSE;
			   bBusy:=FALSE;
	           bDone:=FALSE;
			    stAxis.stAxisStatus.bMoving:=FALSE;
				stAxis.stAxisStatus.bCollisionStoped:=TRUE;
				stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
				stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
				stAxis.stAxisStatus.bDiscreteMotion:=FALSE;
			
		   END_IF
	   ELSE
		   IF NOT bJogBackward  THEN 
			   _nStep:=_nStep+10;
		   END_IF
	       IF (stAxis.stNcTOPLC.nAxisState=2) THEN
			   _nStep:=0;
			   stAxis.stPLCTONC.bNcStart:=FALSE;
			   stAxis.stPLCTONC.bNcEnable:=FALSE;
			   bBusy:=FALSE;
	           bDone:=FALSE;
			   stAxis.stAxisStatus.bMoving:=FALSE;
			   stAxis.stAxisStatus.bCollisionStoped:=TRUE;
			    stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
				stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
				stAxis.stAxisStatus.bDiscreteMotion:=FALSE;
			
		   END_IF
	   END_IF
       
		
   40:
  	
		IF (stAxis.stAxisStatus.nNcCycleCounter<>0)THEN
			A_StopPathGeneration();
			 stAxis.stPLCTONC.bNcStart:=TRUE;
			_nStep:=45;
	    ELSE
		   _nStep:=0;
           bDone:=FALSE;
		   bBusy:=FALSE;
		   stAxis.stAxisStatus.bMoving:=FALSE;
		   stAxis.stPLCTONC.bNcStart:=FALSE; 
	       
		   stAxis.stAxisStatus.bDiscreteMotion:=FALSE;
		   stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
		   stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
		END_IF 
	45:
	    _nStep:=50;
    50:
	  
	    IF (stAxis.stNcTOPLC.nAxisState=2)THEN
	       _nStep:=_nStep+10; 
		   bBusy:=FALSE;
           bDone:=TRUE;
          (******change axis state********)
			stAxis.stPLCTONC.bNcStart:=FALSE;
			
		    _fbDoneTon(IN:=FALSE, PT:=tcDoneTime , Q=> , ET=> );
	     END_IF
	60:
       //  _fbDoneTon(IN:=TRUE, PT:=tcDoneTime , Q=> , ET=> );
       // IF _fbDoneTon.Q THEN
			  bDone:=FALSE;
			  _fbDoneTon(IN:=FALSE, PT:=tcDoneTime , Q=> , ET=> );
			  _nStep:=0;
			   bDone:=FALSE;
			  
			  stAxis.stAxisStatus.bMoving:=FALSE;
			  stAxis.stAxisStatus.bDiscreteMotion:=FALSE;
			  stAxis.stPLCTONC.bNcEnable:=FALSE;
			  stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
			  stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
			 
	    // END_IF	    
	70:
       IF (stAxis.stAxisStatus.nNcCycleCounter<>0)THEN
			A_StopPathGeneration();
			stAxis.stPLCTONC.bNcStart:=TRUE;
			stAxis.stAxisStatus.bStoppingFlag:=TRUE;
			_nStep:=80;
	   ELSE
		  (* _nStep:=0;
           bDone:=FALSE;
		   bBusy:=FALSE;
		   bCommandAborted:=TRUE;
		   stAxis.stAxisStatus.bMoving:=FALSE;
		   stAxis.stPLCTONC.bNcStart:=FALSE; 
		   stAxis.stAxisStatus.bDiscreteMotion:=FALSE;
		  
		   stAxis.stPLCTONC.bNcEnable:=FALSE;
		   stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
		   stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;*)
		   _nStep:=90;
		END_IF
	
    80:
	    //stAxis.stPLCTONC.bNcStart:=FALSE;
	    IF (stAxis.stNcTOPLC.nAxisState=2)THEN
	      
			_nStep:=_nStep+10; 
			stAxis.stPLCTONC.bNcStart:=FALSE;
			stAxis.stAxisStatus.bStoppingFlag:=FALSE;
		  
	     END_IF
     90:
       
			  bCommandAborted:=TRUE;
			 bBusy:=FALSE;
			 bDone:=FALSE;
			  _fbDoneTon(IN:=FALSE, PT:=tcDoneTime , Q=> , ET=> );
			  _nStep:=0;
			 //  _eCommand:=E_Command.COMMAND_IDLE;
			  stAxis.stAxisStatus.bMoving:=FALSE;
			  stAxis.stAxisStatus.bDiscreteMotion:=FALSE;
			  stAxis.stPLCTONC.bNcEnable:=FALSE;
			  stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
			  stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
			 
    100: (************error handle***********)
         bBusy:=FALSE;
	     bError:=TRUE;
	     bDone:=FALSE;
	     bCommandAborted:=FALSE;
	     stAxis.stAxisStatus.bError:=TRUE;
		 stAxis.stAxisStatus.nErrorId:=nErrorID;
	     stAxis.stAxisStatus.bMoving:=FALSE;
		 stAxis.stAxisStatus.bDiscreteMotion:=FALSE;
		 
		 stAxis.stPLCTONC.bNcStart:=FALSE;
	     stAxis.stPLCTONC.bNcEnable:=FALSE;
		 stAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
		 stAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
	     _nStep:=0;
		 
	110:
	    bCommandAborted:=TRUE;
	    bBusy:=FALSE;
	    bDone:=FALSE;
	    _nStep:=0; 
	    stAxis.stAxisStatus.bMoving:=FALSE;
		

END_CASE

A_UpstateStatus();
