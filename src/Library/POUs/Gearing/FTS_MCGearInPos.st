// PATH: _root/Device/Plc Logic/Application/Library/POUs/Gearing/FTS_MCGearInPos
// === DECLARATION ===
FUNCTION_BLOCK FTS_MCGearInPos
VAR_IN_OUT
	stMasterAxis: ST_Axis;
	stSlaveAxis: ST_Axis;
END_VAR
VAR_INPUT
	bExecute: BOOL;
	bCollsionNotValid: BOOL := FALSE;
	bAvoidReversal: BOOL := FALSE;
	nRatioNumerator: UDINT := 1;
	nRatioDenominator: UDINT := 1;
	fMasterSyncPosition: LREAL;
	fSlaveSyncPosition: LREAL;
	fMasterStartDistance: LREAL;
	///主轴同步最大速度
	fVelocity: LREAL;
	fAcceleration: LREAL;
	fDeceleration: LREAL;
	fJerk: LREAL;
	fGap: LREAL;
	fPosition: LREAL;
	eDirection: E_Direction;
	eBufferMode: E_MCBufferMode := E_MCBufferMode.ABORTING;
END_VAR
VAR_OUTPUT
	bStartSync: BOOL;
	bInSync: BOOL;
	bBusy: BOOL;
	bActive: BOOL;
	bCommandAborted: BOOL;
	bError: BOOL;
	nErrorId: UDINT;
END_VAR
VAR
	_bPathCalDone: BOOL := FALSE;
	_bSegOver: BOOL := FALSE;
	_bGearParamErr: BOOL := FALSE;
	_bParamError: BOOL := FALSE;
	_bAbsExecute: BOOL;
	_nStep: INT;
	_nSysType: UINT;
	_nCycleCount: UDINT := 0;
	///02.24
	_nLastNcCycleCounter: UDINT;
	///02.24
	_nDealtNcCycleCounter: UDINT;
	///02.24
	_nLastCycleCounter: UDINT;
	///02.24
	_nDealtCycleCounter: UDINT;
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
	_fDeat_X: LREAL;
	_fSlaveSyncPos: LREAL;
	_eCommand: E_Command := E_Command.COMMAND_IDLE;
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
	///03.04
	_fbEnbleTrig: F_TRIG;
	_fbGearOutFtrig: F_TRIG;
	///_fbEnbleTrig        :R_TRIG;
	_fbTraPlanning: FB_TrajectoryPlanning;
	///_fbMCMoveAbsolute   :FTS_MCMoveAbsoluteSpy;
	_fbMCMoveAbsolute: FTS_MCMoveAbsolute;
END_VAR
VAR CONSTANT
	fDealtPos: REAL := 10000;
	fPositivePosSet: LREAL := 10000000;
	fNegativePosSet: LREAL := -10000000;
	fCycleTime: LREAL := 0.001;
END_VAR

// === IMPLEMENTATION ===
// 前置、后置配置
IF (eDirection=E_Direction.DIRECTION_POSITIVE)THEN
	IF (stSlaveAxis.stAxisStatus.pPremover=0)THEN 
		_pPremover:=ADR(_stAxisNo);
	ELSE
		_pPremover:=stSlaveAxis.stAxisStatus.pPremover;
	END_IF
ELSE
	IF (stSlaveAxis.stAxisStatus.pAftermover=0)THEN 
		_pPremover:=ADR(_stAxisNo);
	ELSE
		_pPremover:=stSlaveAxis.stAxisStatus.pAftermover;
	END_IF
END_IF
A_CommandCheck();

// 02.24增加task事件判断
IF (_nStep<>0)THEN 
	_nCycleCount:=_nCycleCount+1;
ELSE
	_nCycleCount:=0;
END_IF

//_fNcTime:=stSlaveAxis.stAxisStatus.nNcCycleCounter*fCycleTime;

CASE _nStep  OF 
	0:
	    IF NOT bExecute THEN 
			bError        :=FALSE;  
            nErrorId      :=0; 
			bCommandAborted:=FALSE;  
			_eCommand:=E_Command.COMMAND_IDLE;
		END_IF
	    RETURN ;
		
	10:
	    
	    bBusy:=TRUE;        
        bActive:=TRUE;      
        bCommandAborted:=FALSE;  
        bError        :=FALSE;  
        nErrorId      :=0;  
		bInSync:=FALSE;
		A_ParamCheck();
		_nStep:=15;
        
		stSlaveAxis.stAxisStatus.pMaster:=ADR(stMasterAxis);
	    A_PathGaneration();
		stSlaveAxis.stAxisStatus.bSynchronizedMotion:=TRUE;
	    IF _bPathCalDone THEN 
		   stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_GEARINPOS;
		   _eCommand:=E_Command.COMMAND_GEARINPOS;
		   stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_PLOYNOM3;
		   stSlaveAxis.stPLCTONC.bNcStart:=TRUE;
		   stSlaveAxis.stPLCTONC.bNcEnable:=TRUE;
		  
		   bStartSync:=TRUE;
		   _nStep:=20;
		   _bPathCalDone:=FALSE;
	    END_IF
		IF  _bParamError  THEN      //参数设置错误
			_nStep:=100;
			_bParamError:=FALSE;
		END_IF
		IF _bGearParamErr  THEN      //参数设置错误
			_nStep:=100;
			
			_bGearParamErr:=FALSE;
		END_IF
		
	20:
		 _nStep:=25;
		 //自动计算nc task和规划task 02.24
		 _nDealtCycleCounter:=_nCycleCount-_nLastCycleCounter;
		 _nDealtNcCycleCounter:=stSlaveAxis.stAxisStatus.nNcCycleCounter_WP-_nLastNcCycleCounter;
		 IF (_nDealtCycleCounter< _nDealtNcCycleCounter)THEN
			  stSlaveAxis.stPLCTONC.bNcStart:=FALSE;     //12.27
		 END_IF
	25:
	    stSlaveAxis.stPLCTONC.bNcStart:=FALSE;
		IF ABS(stSlaveAxis.stNcTOPLC.fActPos)>=ABS(_fSlaveSyncPos)THEN
			bStartSync:=FALSE;
			bInSync:=TRUE;
			//stSlaveAxis.stPLCTONC.bNcStart:=TRUE;
		    //stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_FOLLOW;
			stSlaveAxis.stAxisStatus.bSlave:=TRUE;
			_nStep:=30;
			
		END_IF
		IF bAvoidReversal THEN     // 禁止反转
			IF (stSlaveAxis.stNcTOPLC.fActVelo<0) THEN 
				_nStep:=100;
				nErrorId:=30399;
			END_IF
		
		END_IF
	30:	
		_nStep:=_nStep+10;
	    
	40:

		 stSlaveAxis.stPLCTONC.bNcStart:=FALSE;
		 
    50:  //gearout handle 
	     IF (stSlaveAxis.stNcTOPLC.fActVelo>0)THEN
			 _bAbsExecute:=TRUE;
         
		 END_IF
		 stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
	      _nStep:=55;  
	55: 
	     
		// stSlaveAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
	     _bAbsExecute:=FALSE;
		 IF NOT _fbMCMoveAbsolute.bError THEN
			IF NOT _fbMCMoveAbsolute.bBusy AND  NOT _fbMCMoveAbsolute.bDone THEN

				_nStep:=0;
				stSlaveAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
				stSlaveAxis.stPLCTONC.bNcStart:=FALSE;
				stSlaveAxis.stPLCTONC.bNcEnable:=FALSE;
				stSlaveAxis.stAxisStatus.bMoving:=FALSE;
				stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
				stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
				stSlaveAxis.stAxisStatus.bSlave:=FALSE;
			    bBusy:=FALSE;
			    stSlaveAxis.stAxisStatus.bMoving:=FALSE;
			    bInSync:=FALSE;
			    bActive:=FALSE;
				bStartSync:=FALSE;
				bCommandAborted:=TRUE;
				_bAbsExecute:=FALSE;
				_bPathCalDone:=FALSE;
			
			END_IF
		ELSE
			_nStep:=100;
			nErrorId :=_fbMCMoveAbsolute.nErrorId;
		END_IF
	
    
	80:  // stop  handle
	     IF (stSlaveAxis.stAxisStatus.nNcCycleCounter<>0) AND (stSlaveAxis.stNcTOPLC.fActVelo>0) THEN 
			 A_StopPathGeneration();
			 stSlaveAxis.stPLCTONC.bNcStart:=TRUE;
			 stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_ABSOLUTE;
			 stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_TSHAPED;
			 stSlaveAxis.stAxisStatus.bSlave:=FALSE;
		
		 ELSE
			   _nStep:=0;
			   stSlaveAxis.stPLCTONC.bNcStart:=FALSE;
			   stSlaveAxis.stPLCTONC.bNcEnable:=FALSE;
			   bBusy:=FALSE;
			   bStartSync:=FALSE;
			   bInSync:=FALSE;
			   bActive:=FALSE;
			   bCommandAborted:=TRUE;
			   stSlaveAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
			   stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
		       stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
			    stSlaveAxis.stAxisStatus.bSlave:=FALSE;
		 END_IF
	 
	90:
	     IF (stSlaveAxis.stNcTOPLC.nAxisState=2)THEN
		       _nStep:=0;
			   stSlaveAxis.stPLCTONC.bNcStart:=FALSE;
			   stSlaveAxis.stPLCTONC.bNcEnable:=FALSE;
			   bBusy:=FALSE;
			   bStartSync:=FALSE;
			   bInSync:=FALSE;
			   bActive:=FALSE;
			   bCommandAborted:=TRUE;
			   stSlaveAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
			   stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
		       stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
	      END_IF 
	
	100:
	     bBusy:=FALSE;
	     bError:=TRUE;
	     bActive:=FALSE;
	     bInSync:=FALSE;
	     bStartSync:=FALSE;
	     stSlaveAxis.stAxisStatus.bError:=TRUE;
		 stSlaveAxis.stAxisStatus.nErrorId:=nErrorId;
	     _nStep:=0;
		 stSlaveAxis.stPLCTONC.bNcStart:=FALSE;
	     stSlaveAxis.stPLCTONC.bNcEnable:=FALSE;
		 stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
		 stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
         stSlaveAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
	     stSlaveAxis.stAxisStatus.bSlave:=FALSE;
		 
	110:
	     bBusy:=FALSE;
	     bActive:=FALSE;
	     bInSync:=FALSE;
	     bStartSync:=FALSE;
		 bStartSync:=FALSE;
         bCommandAborted:=TRUE;
	     _nStep:=0;	
		 stSlaveAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
END_CASE
A_GearOutStop();
A_UpstateStatus();



