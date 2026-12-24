// PATH: _root/Device/Plc Logic/Application/Library/POUs/Gearing/FTS_GearInPos_V2
// === DECLARATION ===
FUNCTION_BLOCK FTS_GearInPos_V2
VAR_IN_OUT
	stMasterAxis: ST_Axis;
	stSlaveAxis: ST_Axis;
END_VAR
VAR_INPUT
	bExecute: BOOL;
	bCollsionNotValid: BOOL := FALSE;
	nRatioNumerator: UDINT := 1;
	nRatioDenominator: UDINT := 1;
	fMasterSyncPosition: LREAL;
	fSlaveSyncPosition: LREAL;
	fMasterStartDistance: LREAL;
	///主轴速度同步位置
	fVelocity: LREAL;
	fAcceleration: LREAL;
	fDeceleration: LREAL;
	fJerk: LREAL;
	fGap: LREAL;
	fPosition: LREAL;
END_VAR
VAR_OUTPUT
	bStartSync: BOOL;
	bInSync: BOOL;
	bBusy: BOOL;
	bActive: BOOL;
	bCommandAborted: BOOL;
	bError: BOOL;
	nErrorID: UDINT;
END_VAR
VAR
	_bPathCalDone: BOOL := FALSE;
	_bSegOver: BOOL := FALSE;
	_bGearParamErr: BOOL := FALSE;
	_bParamError: BOOL := FALSE;
	_nStep: INT;
	_nSysType: UINT;
	_fDelat_Pos: LREAL;
	_fB: LREAL;
	_fA: LREAL;
	_fC: LREAL;
	_fDelatS: LREAL;
	_fDelatT: LREAL;
	_fMaterTime: LREAL;
	_fDelat: LREAL;
	_fAccTime: LREAL;
	_fCalVeMax: LREAL;
	_fCalVeMin: LREAL;
	_fMasterVelo: LREAL;
	_fGearVelo: LREAL;
	_fSetVelo: LREAL;
	_fExpVelo: LREAL;
	_fAcc: LREAL;
	_fPosMin: LREAL;
	_fStartPos: LREAL;
	_fClampLength: LREAL;
	_fGap: LREAL;
	_fDistance: LREAL;
	_fNcTime: LREAL;
	_fPostion: LREAL;
	_fPrePosition: LREAL;
	_fDec: LREAL;
	_fPrePositionTemp: LREAL;
	_fSetPos: LREAL;
	_fVelo_De: LREAL;
	_fVelo_Max: LREAL;
	_fVelo_Max1: LREAL;
	_fVelo_Max2: LREAL;
	_fVelo_Min: LREAL;
	_fVelo_Min1: LREAL;
	_fVelo_Min2: LREAL;
	_fSlaveSyncPos: LREAL;
	_fVeloRatio: LREAL;
	_pPremover: POINTER TO ST_Axis;
	_stTimeInfoTemp: ST_TimeRef;
	_stTimeInfo: ST_TimeRef;
	_stPathPointTemp: ST_Point;
	_stPathNoPoint: ST_Point;
	_stPathRef: ST_PathRef;
	_stNoPathRef: ST_PathRef;
	_stAxisNo: ST_Axis;
	_stPolynom5Factor: ST_Polynom5Factor;
	_fbTrig: R_TRIG;
	_fbGearOutFtrig: F_TRIG;
	_fbEnbleTrig: R_TRIG;
	_fbTraPlanning: FB_TrajectoryPlanning;
END_VAR
VAR CONSTANT
	fDealtPos: REAL := 50000;
	fPositivePosSet: LREAL := 10000000;
	fNegativePosSet: LREAL := -10000000;
	fCycleTime: LREAL := 0.001;
END_VAR

// === IMPLEMENTATION ===

A_CommandCheck();

_fNcTime:=stSlaveAxis.stAxisStatus.nNcCycleCounter*fCycleTime;

CASE _nStep  OF 
	0:
	    IF NOT bExecute THEN 
			bError        :=FALSE;  
            nErrorID      :=0; 
		END_IF
	    RETURN ;
		
	10:
	    
	    bBusy:=TRUE;        
        bActive:=FALSE;      
        bCommandAborted:=FALSE;  
        bError        :=FALSE;  
        nErrorID      :=0;  
		bInSync:=FALSE;
		A_ParamCheck();
     
	    A_PathGaneration();
		stSlaveAxis.stAxisStatus.bSynchronizedMotion:=TRUE;
	    IF _bPathCalDone THEN 
		   stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_ABSOLUTE;
		   stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_TSHAPED;
		   stSlaveAxis.stPLCTONC.bNcStart:=TRUE;
		   stSlaveAxis.stPLCTONC.bNcEnable:=TRUE;
		   bStartSync:=TRUE;
		   _nStep:=15;
		   _bPathCalDone:=FALSE;
	    END_IF

		IF  _bParamError  THEN      //参数设置错误
			_nStep:=100;
			nErrorID:=30386;
			_bParamError:=FALSE;
		END_IF
		IF _bGearParamErr  THEN      //参数设置错误
			_nStep:=100;
			nErrorID:=30387;
			_bGearParamErr:=FALSE;
		END_IF
		
	15:
	    //stSlaveAxis.stPLCTONC.bNcStart:=FALSE;
		 _nStep:=20;
	20:
	    stSlaveAxis.stPLCTONC.bNcStart:=FALSE;
		IF ABS(stSlaveAxis.stNcTOPLC.fActPos)>=ABS(fSlaveSyncPosition)THEN
			bStartSync:=FALSE;
			bInSync:=TRUE;
			stSlaveAxis.stPLCTONC.bNcStart:=TRUE;
		    stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_FOLLOW;
			stSlaveAxis.stAxisStatus.bSlave:=TRUE;
			stSlaveAxis.stAxisStatus.stPathRef.fVeloRatio:=_fVeloRatio;
			_nStep:=_nStep+10;
			
		END_IF
	30:	
	   
		_nStep:=_nStep+10;
	    
	40:
      
		 stSlaveAxis.stPLCTONC.bNcStart:=FALSE;
		 
    50:  //gearout handle 
	     A_PathReGaneration();
         stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_ABSOLUTE;
		 stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_TSHAPED;
		 stSlaveAxis.stAxisStatus.eMotionState:=E_MCAxisStates.MC_AXISSTATE_DISCRETEMOTION; 
		 stSlaveAxis.stAxisStatus.bSlave:=FALSE;
         stSlaveAxis.stPLCTONC.bNcStart:=TRUE;
		 
         _nStep:=55;
		 IF _bSegOver THEN 
			  _nStep:=80;
			  stSlaveAxis.stPLCTONC.bNcStart:=FALSE;
			  _bSegOver:=FALSE;
		 END_IF
	55:
	     _nStep:=60;
	
    60:
	   stSlaveAxis.stPLCTONC.bNcStart:=FALSE;
	   IF (stSlaveAxis.stNcTOPLC.nAxisState=2) THEN
			   _nStep:=0;
			   stSlaveAxis.stPLCTONC.bNcStart:=FALSE;
			   bBusy:=FALSE;
			   stSlaveAxis.stAxisStatus.bMoving:=FALSE;
			   bStartSync:=FALSE;
			   bInSync:=FALSE;
			   //stSlaveAxis.stAxisStatus.eMotionState:=E_MCAxisStates.MC_AXISSTATE_STANDSTILL;
			   stSlaveAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
			   stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
		       stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
			   stSlaveAxis.stAxisStatus.bSlave:=FALSE;
			   stSlaveAxis.stPLCTONC.bNcEnable:=FALSE;
			   
		 END_IF
	80:  // stop  handle
	     A_StopPathGeneration();
		 stSlaveAxis.stPLCTONC.bNcStart:=TRUE;
		 stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_ABSOLUTE;
		 stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_TSHAPED;
		 stSlaveAxis.stAxisStatus.bSlave:=FALSE;
	     _nStep:=_nStep+10;
	 
	90:
	     IF (stSlaveAxis.stNcTOPLC.nAxisState=2)THEN
		       _nStep:=0;
			   stSlaveAxis.stPLCTONC.bNcStart:=FALSE;
			   stSlaveAxis.stPLCTONC.bNcEnable:=FALSE;
			   bBusy:=FALSE;
			   bStartSync:=FALSE;
			   bInSync:=FALSE;
			   bCommandAborted:=TRUE;
			   //stSlaveAxis.stAxisStatus.eMotionState:=E_MCAxisStates.MC_AXISSTATE_STANDSTILL;
			   stSlaveAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
			   stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
		       stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
	      END_IF 
	
	100:
	     bBusy:=FALSE;
	     bError:=TRUE;
	     bActive:=FALSE;
	     bInSync:=FALSE;
	     (*IF NOT bCommandAborted THEN
	          stSlaveAxis.stAxisStatus.eMotionState:=E_MCAxisStates.MC_AXISSTATE_ERRORSTOP; 
	     END_IF*) 
	     stSlaveAxis.stAxisStatus.bError:=TRUE;
		 stSlaveAxis.stAxisStatus.nErrorId:=nErrorID;
	     _nStep:=0;
		 stSlaveAxis.stPLCTONC.bNcStart:=FALSE;
	     stSlaveAxis.stPLCTONC.bNcEnable:=FALSE;
		 stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
		 stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
         stSlaveAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
	 
END_CASE
A_UpstateStatus();


