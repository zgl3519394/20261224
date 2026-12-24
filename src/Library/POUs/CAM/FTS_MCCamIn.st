// PATH: _root/Device/Plc Logic/Application/Library/POUs/CAM/FTS_MCCamIn
// === DECLARATION ===
FUNCTION_BLOCK FTS_MCCamIn
VAR_IN_OUT
	stMasterAxis: ST_Axis;
	stSlaveAxis: ST_Axis;
END_VAR
VAR_INPUT
	bExecute: BOOL;
	bCollsionNotValid: BOOL := FALSE;
	bAvoidReversal: BOOL := FALSE;
	fMasterOffset: LREAL;
	fSlaveOffset: LREAL;
	fMasterScaling: LREAL := 1.0;
	fSlaveScaling: LREAL := 1.0;
	fPosition: LREAL;
	fAcceleration: LREAL;
	fDeceleration: LREAL;
	fJerk: LREAL;
	fGap: LREAL;
	eStartMode: E_StartMode;
	eDirection: E_Direction;
	stCamTableID: ST_CamID;
END_VAR
VAR_OUTPUT
	bInSync: BOOL;
	bBusy: BOOL;
	///单周期执行完成
	bEndOfProfile: BOOL;
	bActive: BOOL;
	bCommandAborted: BOOL;
	bError: BOOL;
	nErrorID: UDINT;
END_VAR
VAR
	_bPathCalDone: BOOL := FALSE;
	_bSegDone: BOOL := FALSE;
	_bParamError: BOOL := FALSE;
	_bCamInError: BOOL := FALSE;
	_bCamInSlaveError: BOOL := FALSE;
	_bAbsExecute: BOOL;
	_bMasterClib: BOOL := FALSE;
	_nStep: INT;
	_nIndex: UINT;
	_nSubIndex: UINT;
	_nPointNum: UINT;
	_nFindIndex: UINT;
	_nCuPointIndex: UINT;
	_nSysType: UINT;
	/// _nErrorId        : UDINT;
	_fSetVelo: LREAL;
	_fAcc: LREAL;
	_fStartPos: LREAL;
	_fMasterStartPos: LREAL;
	_fStartPos_1: LREAL;
	_fMasterStartPos_1: LREAL;
	_fClampLength: LREAL;
	_fGap: LREAL;
	_fDistance: LREAL;
	_fNcTime: LREAL;
	_fPostion: LREAL;
	_fMaxPos: LREAL;
	_fMinPos: LREAL;
	_fMaxVel: LREAL;
	_fMaxAcc: LREAL;
	_fMaxAcc_1: LREAL;
	_fMaxJec_1: LREAL;
	_fMaxJec: LREAL;
	_fDec: LREAL;
	_fSetPos: LREAL;
	_fPrePosition: LREAL;
	_Dealt_X: LREAL;
	_fFirsCyclePos: LREAL;
	_fClibPos: LREAL;
	_eMotionMode: E_StartMode;
	_eCommand: E_Command := E_Command.COMMAND_IDLE;
	_pPremover: POINTER TO ST_Axis;
	_stAxisNo: ST_Axis;
	_stAxis_Point: ST_Point;
	_stCamNoParam: ST_CamParam;
	_fbTrig: R_TRIG;
	///03.04
	_fbEnbleTrig: F_TRIG;
	_fbCamOutFtrig: F_TRIG;
	_fbUpdateTrig: R_TRIG;
	_fbDoneTon: TON;
	_astCamXYVA: ARRAY[0..255] OF ST_CamXYVA;
	_stCamXY: ST_CamXY;
	_fbTraPlanning: FB_TrajectoryPlanning;
	///_fbMCMoveAbsolute   :FTS_MCMoveAbsoluteSpy;
	_fbMCMoveAbsolute: FTS_MCMoveAbsolute;
END_VAR
VAR CONSTANT
	tcDoneTime: TIME := TIME#100ms;
	cDealtGap: REAL := 2000;
	cGapSet: LREAL := 100000;
	cCycleTime: LREAL := 0.001;
	cMaxCamPoints: UINT := 10;
	cPointBuffer: UINT := 10;
	cMasterPosDealt: LREAL := 10000;
	cSlavePosDealt: LREAL := 10000;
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


CASE _nStep  OF 
	0:
	     IF NOT bExecute THEN 
		   bError:=FALSE;
		   nErrorId:=0;
		   bEndOfProfile:=FALSE;
		   bCommandAborted:=FALSE;
		   _bMasterClib:=FALSE;
		   _eCommand:=E_Command.COMMAND_IDLE;
	     END_IF
		 RETURN;
	10:  
	
		 bBusy:=TRUE;        
         bActive:=TRUE;      
         bCommandAborted:=FALSE;  
         bError        :=FALSE;  
         nErrorID      :=0;  
		 bEndOfProfile:=FALSE;
		 bInSync:=TRUE;
		 _nCuPointIndex:=0;
		 _nStep:=_nStep+10;
		 A_ParamCheck();
	     IF _bParamError THEN
			_nStep:=100;
			_bParamError:=FALSE;
		 END_IF
	
	 20:  
	      stSlaveAxis.stAxisStatus.bSynchronizedMotion:=TRUE;
          A_PathGenaration();
		  IF _bPathCalDone THEN
			  stSlaveAxis.stPLCTONC.bNcEnable:=TRUE;
			  stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_CAMIN;
			  _eCommand:=E_Command.COMMAND_CAMIN;  
			  stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_PLOYNOM5;
			  IF (stSlaveAxis.stNcTOPLC.nCuSegIndex>=(stCamTableID.nElements-2))THEN 
				  _nStep:=25;
			  END_IF 
			  IF bAvoidReversal THEN  //禁止反转报警
                  IF stSlaveAxis.stNcTOPLC.fActVelo<0 THEN     
				     _nStep:=100;
			         nErrorID :=32444;
			      END_IF
			  END_IF 
		  END_IF
		  IF _bCamInError THEN
			_nStep:=100;
			_bCamInError:=FALSE;
		  END_IF
		  
	
	25:
	    _nStep:=30;
		//stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;   //12.31
	30:
	    (*IF stSlaveAxis.stNcTOPLC.fActVelo<0 THEN     //禁止反转报警
				  _nStep:=100;
			      nErrorID :=32444;
	    END_IF*)
		IF bAvoidReversal THEN  //禁止反转报警
              IF stSlaveAxis.stNcTOPLC.fActVelo<0 THEN     
				  _nStep:=100;
			      nErrorID :=32444;
			   END_IF
		END_IF
        IF (stSlaveAxis.stNcTOPLC.nAxisState=2) THEN
			 IF NOT stCamTableID.bPeriodic  THEN   //单周期
			       _nStep:=50;
			       bEndOfProfile:=TRUE;
			     
				  _bPathCalDone:=FALSE;
				  _bAbsExecute:=TRUE;
				  _bMasterClib:=FALSE;
			ELSE
				stSlaveAxis.stPLCTONC.bNcEnable:=FALSE;
				_bPathCalDone:=FALSE;
				_nStep:=20;
				_nCuPointIndex:=0;
			END_IF
	     END_IF
	
	 40:   //camout 解除同步
	     IF (stSlaveAxis.stNcTOPLC.fActVelo>0)THEN
			 _bAbsExecute:=TRUE;
		 END_IF
         stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
		 bEndOfProfile:=FALSE;
		 _nStep:=50;
		 
	   
	 50:
	    stSlaveAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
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
				
			    bBusy:=FALSE;
			    stSlaveAxis.stAxisStatus.bMoving:=FALSE;
				bCommandAborted:=TRUE;
			    bInSync:=FALSE;
			    bActive:=FALSE;
				_bAbsExecute:=FALSE;
				_bPathCalDone:=FALSE;
				 //bEndOfProfile:=false;
			     _bMasterClib:=FALSE;
			END_IF
		ELSE
			_nStep:=100;
			nErrorID :=_fbMCMoveAbsolute.nErrorId;
		END_IF
	
	 80:  // disable stop 
	     IF (stSlaveAxis.stAxisStatus.nNcCycleCounter<>0)THEN 
			 A_StopPathGeneration();
			 stSlaveAxis.stPLCTONC.bNcStart:=TRUE;
			 stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_ABSOLUTE;
			 stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_TSHAPED;
			 _nStep:=_nStep+10;
	     ELSE
			 _nStep:=95;
			 
		 END_IF 
		  
    90:  
         IF (stSlaveAxis.stNcTOPLC.nAxisState=2)THEN
			 stSlaveAxis.stPLCTONC.bNcEnable:=FALSE;
		     stSlaveAxis.stPLCTONC.bNcStart:=FALSE;
			 
			 _nStep:=95;
	      END_IF 
	95:
	      bBusy:=FALSE;
		  bInSync:=FALSE;
		  bActive:=FALSE;
		  bEndOfProfile:=FALSE;
		  bCommandAborted:=TRUE;
		  stSlaveAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
		  stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
		  stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
		  _bPathCalDone:=FALSE;
		  _bMasterClib:=FALSE;
	      _nStep:=0;
	
	100:  //error handle 
	     bBusy:=FALSE;
	     bError:=TRUE;
	     bActive:=FALSE;
	     bInSync:=FALSE;
		 bEndOfProfile:=FALSE;
	     stSlaveAxis.stAxisStatus.bError:=TRUE;
		 stSlaveAxis.stAxisStatus.nErrorId:=nErrorID;
	     _nStep:=0;
		 stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
		 stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
         stSlaveAxis.stPLCTONC.bNcEnable:=FALSE;
		  _bPathCalDone:=FALSE;
		  stSlaveAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
	    _bMasterClib:=FALSE;
		
	110:
	      bBusy:=FALSE;
		  bInSync:=FALSE;
		  bActive:=FALSE;
		  bEndOfProfile:=FALSE;
		  bCommandAborted:=TRUE;
		  //stSlaveAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
		 // stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
		  //stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
		  _bPathCalDone:=FALSE;
		  _bMasterClib:=FALSE;
	      _nStep:=0;
END_CASE
A_CamOutStop();
A_UpstateStatus();
