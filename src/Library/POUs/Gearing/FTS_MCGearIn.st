// PATH: _root/Device/Plc Logic/Application/Library/POUs/Gearing/FTS_MCGearIn
// === DECLARATION ===
{attribute 'no_assign'}
FUNCTION_BLOCK FTS_MCGearIn
VAR_IN_OUT
	stMasterAxis: ST_Axis;
	stSlaveAxis: ST_Axis;
END_VAR
VAR_INPUT
	bExecute: BOOL;
	nRatioNumerator: DINT := 1;
	nRatioDenominator: UDINT := 1;
	fAcceleration: LREAL;
	fDeceleration: LREAL;
	fJerk: LREAL;
	eBufferMode: E_MCBufferMode := E_MCBufferMode.ABORTING;
END_VAR
VAR_OUTPUT
	bInGear: BOOL;
	bBusy: BOOL;
	bActive: BOOL;
	bCommandAborted: BOOL;
	bError: BOOL;
	nErrorId: UDINT;
END_VAR
VAR
	_bPrepareDone: BOOL;
	_bMasterStop: BOOL;
	_bSegOver: BOOL := FALSE;
	_bDeleteNodeOk: BOOL := FALSE;
	_bParamError: BOOL := FALSE;
	_bVeloExecute: BOOL := FALSE;
	_nStep: INT;
	_nCuRoadID: UINT;
	_nSysType: UINT;
	_fGap: LREAL;
	_fMaserGap: LREAL;
	_fPostion: LREAL;
	_fClampLength: LREAL;
	_fDistance1: LREAL;
	_fDistance2: LREAL;
	_fAcc: LREAL;
	_fDec: LREAL;
	_fNewClampLength: LREAL;
	_fGearRatio: LREAL;
	_eCommand: E_Command := E_Command.COMMAND_IDLE;
	_eDirection: E_Direction := 1;
	_stPathRef: ST_PathRef;
	_stNoPathRef: ST_PathRef;
	_stPathReftemp: ST_PathRef;
	_stPrePathRef: ST_PathRef;
	_pPremover: POINTER TO ST_Axis;
	///03.04
	_fbEnbleTrig: F_TRIG;
	_fbGearOutFtrig: F_TRIG;
	_fbTrig: R_TRIG;
	_fbWaitTon: TON;
	_fbAxisGroupList: FTS_AxisGroupList;
	_fbMoveVelocity: FTS_MCMoveVelocity;
END_VAR
VAR CONSTANT
	tcDoneTime: TIME := TIME#100ms;
	tcWaitTime: TIME := TIME#1s0ms;
	nRoadNum: UINT := 10;
END_VAR

// === IMPLEMENTATION ===

A_CommandCheck();


CASE  _nStep  OF 
	0:
	     IF NOT bExecute THEN 
			  bError:=FALSE;
			  nErrorId:=0;
			  bInGear:=FALSE;
			  bCommandAborted:=FALSE;
			  _bDeleteNodeOk:=FALSE;
			  _eCommand:=E_Command.COMMAND_IDLE;
		 END_IF
	     RETURN  ;
		 
    10:   //position prepare
	    
	     bBusy:=TRUE;
	     bError:=FALSE;
	     bActive:=FALSE;
		 nErrorId:=0;
		 //bInGear:=FALSE;
         A_PosPrepare();
		 A_ParamCheck();
		 IF _bPrepareDone THEN 
			 _nStep:=_nStep+10;
			  _bPrepareDone:=FALSE;
		 END_IF
		 IF _bParamError THEN
			_nStep:=100;
			_bParamError:=FALSE;
		 END_IF
    20:  //axis state change 
	     
		 
		// 分为静态和动态耦合
		bActive:=TRUE;
	    stSlaveAxis.stAxisStatus.pMaster:=ADR(stMasterAxis);
		//A_PathGenaration();
		IF (stSlaveAxis.stAxisStatus.pMaster^.stAxisStatus.nNcCycleCounter=0)THEN
		     stSlaveAxis.stAxisStatus.bSynchronizedMotion:=TRUE;
			 bInGear:=TRUE;
		     _nStep:=_nStep+10;
		    IF (stSlaveAxis.stAxisStatus.nNcCycleCounter<>0)THEN
				_nStep:=100;
		        nErrorID:=30376;
			END_IF
		ELSE
			_bVeloExecute:=TRUE;
			IF NOT _fbMoveVelocity.bError  THEN 
				IF _fbMoveVelocity.bInVelocity THEN
					bInGear:=TRUE;
					stSlaveAxis.stAxisStatus.bSynchronizedMotion:=TRUE;
		            _nStep:=_nStep+10;
			        _bVeloExecute:=FALSE;
				END_IF
			ELSE
	            _nStep:=100;
		        nErrorID:=30377;
			END_IF
		END_IF 
		
		
    30:
	     A_PathGenaration();
		 stSlaveAxis.stPLCTONC.bNcEnable:=TRUE;
		 stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_GEARIN;
		 _eCommand:=stSlaveAxis.stPLCTONC.eCommand;
		 stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_FOLLOWMASTER;
		 stSlaveAxis.stPLCTONC.fGearRatio:=_fGearRatio;
		 
         IF NOT _bDeleteNodeOk THEN      //road切换 节点更新失败
			_nStep:=100;
			nErrorID:=30381;
			_bDeleteNodeOk:=FALSE;
		 END_IF
		 
		 
    50:  // gearout stop  or disenable stop
	    // IF (stSlaveAxis.stAxisStatus.nNcCycleCounter<>0)AND (stSlaveAxis.stNcTOPLC.fActVelo<>0)  THEN 
		IF (stSlaveAxis.stAxisStatus.nNcCycleCounter<>0) AND (stSlaveAxis.stNcTOPLC.fActVelo>0) THEN 
			 A_StopPathGeneration();
			 stSlaveAxis.stPLCTONC.bNcStart:=TRUE;
			 stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_ABSOLUTE;
			 stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_TSHAPED;
			 _nStep:=_nStep+10;
			 
	     ELSE
			 _nStep:=70;
			 stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
			 stSlaveAxis.stPLCTONC.bNcEnable:=FALSE;
		 END_IF 
		  
    60:  
         IF (stSlaveAxis.stNcTOPLC.nAxisState=2)THEN
			 
			stSlaveAxis.stPLCTONC.bNcEnable:=FALSE;
		    stSlaveAxis.stPLCTONC.bNcStart:=FALSE;
			 _nStep:=_nStep+10;
	      END_IF 
    70:
	      bBusy:=FALSE;
		  bInGear:=FALSE;
		  bActive:=FALSE;
		  bCommandAborted:=TRUE;
		  stSlaveAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
		  stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
		  stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
		  _nStep:=0;
	
    100:
	      bBusy:=FALSE;
	      bError:=TRUE;
	      bActive:=FALSE;
	      stSlaveAxis.stPLCTONC.bNcEnable:=FALSE;
		  stSlaveAxis.stPLCTONC.bNcStart:=FALSE;
	      stSlaveAxis.stAxisStatus.bError:=TRUE;
		  stSlaveAxis.stAxisStatus.nErrorId:=nErrorID;
	      _nStep:=0;
		  stSlaveAxis.stPLCTONC.eCommand:=E_Command.COMMAND_IDLE;
		  stSlaveAxis.stPLCTONC.ePlanningMode:=E_PlanningMode.PLANNINGMODE_NONE;
          stSlaveAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
		 
		 
    110:
	     bBusy:=FALSE;
	     bError:=TRUE;
	     bActive:=FALSE;
         bCommandAborted:=TRUE;
	     _nStep:=0;	
		
		 
	
END_CASE
A_DyGearIn();
A_UpstateStatus();
