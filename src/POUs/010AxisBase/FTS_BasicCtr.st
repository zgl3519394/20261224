// PATH: _root/Device/Plc Logic/Application/POUs/010AxisBase/FTS_BasicCtr
// === DECLARATION ===
FUNCTION_BLOCK FTS_BasicCtr
VAR_IN_OUT
	BasicControl: basic_typ;
	BasicStatus: basic_feedback_typ;
	///	vxAxis: Tc2_MC2.AXIS_REF;
	vxAxis: St_Axis;
	masterAxis : St_Axis;
END_VAR
VAR_INPUT
	activeSimulation : BOOL;
	linetype : UINT;
	periodPosition : UDINT;
	moverID: UINT;
END_VAR
VAR
	oldToruqe : LREAL;
	uMoveDelay: UINT;
	gearType :UINT;
	safeStopDealN : UINT;
	safeStopDealP : UINT;
	revers_state : UINT;
	reversDelay : TON;
	PDisabled : BOOL;
	NDisabled : BOOL;
	AxisStep: AxisStep_enum;
	///Function Block
	MC_Power_0: FTS_MCPower;
	///Function Block
	MC_Halt_0: FTS_MCHalt;
	///Function Block
	MC_MoveAbsolute_0: FTS_MCMoveAbsolute;
	MC_MoveModuPos_0: FTS_MCMoveModuloPos;
	MC_MoveAbsoluteFork_0: FTS_MCMoveAbsoluteForkCA;
	MC_MoveAdditive_0 : FTS_MCMoveAdditive; (*Function Block*)
	///Function Block
	MC_Jog_0: FTS_MCJog;
	///Function Block
	MC_Reset_0: FTS_MCReset;
	///Function Block
	MC_Stop_0: FTS_MCStop;
	MC_Home_0: FTS_MCHome;
	MC_GearIn_0:FTS_MCGearIn;
	MC_GearOut_1:FTS_MCGearOut_V2;
	MC_GearOut_0:FTS_MCGearOut;
	MC_GearInPos_0:FTS_MCGearInPos;
	MC_TorqueControl_0 : FTS_MCTorqueControl;
	MC_SetControllerMode_0:FTS_MCSetControllerMode; 
	MC_ReadStatus_0 : FTS_MCStateUpdate;
END_VAR

// === IMPLEMENTATION ===
IF BasicStatus.Status.MonitorStatus.1 AND NOT activeSimulation  THEN
	RETURN;
END_IF
(************************ MC_READSTATUS *************************)
MC_ReadStatus_0(stAxis := vxAxis,bExecute := TRUE);
BasicStatus.AxisState.Disabled             := vxAxis.stAxisStatus.bDisabled;
BasicStatus.AxisState.StandStill           := vxAxis.stAxisStatus.bStandStill;
BasicStatus.AxisState.Stopping             := vxAxis.stAxisStatus.bStopping;
BasicStatus.AxisState.Homing               := vxAxis.stAxisStatus.bHoming;
BasicStatus.AxisState.DiscreteMotion       := vxAxis.stAxisStatus.bDiscreteMotion;
BasicStatus.AxisState.ContinuousMotion     := vxAxis.stAxisStatus.bContinuousMotion;
BasicStatus.AxisState.SynchronizedMotion   := vxAxis.stAxisStatus.bSynchronizedMotion;
BasicStatus.AxisState.ErrorStop            := vxAxis.stAxisStatus.bErrorStop;
BasicStatus.Status.ErrorID                 := vxAxis.stAxisStatus.nErrorId;


(**********safe distance************)
IF BasicControl.Para.SwNegLimit = 0 THEN
	safeStopDealN := 0;
	NDisabled := FALSE;
END_IF

IF BasicControl.Para.SwPosLimit = 0 THEN
	safeStopDealP := 0;
	PDisabled := FALSE;
END_IF
IF BasicControl.Para.SwPosLimit >BasicControl.Para.SwNegLimit THEN
		CASE safeStopDealN OF
		0:
			IF BasicControl.Para.SwNegLimit > 0 
				AND  BasicStatus.Status.ActPosition <= BasicControl.Para.SwNegLimit 
				AND  BasicStatus.Status.ActVelocity <0 THEN
				NDisabled := TRUE;
				safeStopDealN := 1;
			ELSE
				NDisabled := FALSE;
			END_IF
			
		1:
			BasicControl.Command.Stop := TRUE;
				IF ABS(BasicStatus.Status.ActVelocity) < 10000 THEN
					BasicControl.Command.Stop := FALSE;
					SafeStopDealN := 10;
				END_IF
		10:
			IF BasicControl.Para.SwNegLimit = 0 THEN
				SafeStopDealN := 0;
			END_IF
			
			IF BasicStatus.Status.ActPosition > BasicControl.Para.SwNegLimit+10000 
			AND  BasicStatus.Status.ActVelocity >0 THEN
				SafeStopDealN := 0;
			END_IF 
		END_CASE
		
		CASE safeStopDealP OF
		0:
			IF BasicControl.Para.SwPosLimit > 0 
				AND  BasicStatus.Status.ActPosition >= BasicControl.Para.SwPosLimit 
				AND  BasicStatus.Status.ActVelocity >0 THEN
				PDisabled := TRUE;
				safeStopDealP := 1;
			ELSE
				PDisabled := FALSE;
			END_IF
			
		1:
			BasicControl.Command.Stop := TRUE;
				IF ABS(BasicStatus.Status.ActVelocity) < 10000 THEN
					BasicControl.Command.Stop := FALSE;
					SafeStopDealP := 10;
				END_IF
		10:
			IF BasicControl.Para.SwPosLimit = 0 THEN
				SafeStopDealP := 0;
			END_IF
			
			IF BasicStatus.Status.ActPosition < BasicControl.Para.SwPosLimit-10000 
			AND  BasicStatus.Status.ActVelocity < 0 THEN
				SafeStopDealP := 0;
			END_IF 
		END_CASE
ELSE
	safeStopDealN := 0;
	NDisabled := FALSE;
	safeStopDealP := 0;
	PDisabled := FALSE;
END_IF

BasicStatus.Status.MonitorStatus.2 := NDisabled;
BasicStatus.Status.MonitorStatus.3 := PDisabled;
BasicStatus.Status.MonitorStatus.4 := vxAxis.stAxisStatus.bCollisionStoped;
(* central monitoring OF stop command attains a shorter reaction TIME in CASE OF emergency stop *)
IF AxisStep <> AxisStep_enum.STATE_TORQUE_MODE THEN
	BasicStatus.Status.MonitorStatus.0 := FALSE;// not in torque ，torque bit set zero
END_IF

IF BasicStatus.Status.ErrorID <> 0 AND AxisStep < AxisStep_enum.STATE_ERROR THEN
	AxisStep := AxisStep_enum.STATE_ERROR;
ELSIF BasicControl.Command.Power = FALSE AND BasicStatus.Status.ErrorID = 0 THEN
	BasicControl.Command.ErrorAcknowledge := FALSE;
	AxisStep := AxisStep_enum.STATE_WAIT;
END_IF
(******************CHECK FOR STOP COMMAND************************)
    IF (BasicControl.Command.Stop = TRUE) THEN
        IF ((AxisStep >= AxisStep_enum.STATE_HOME) AND (AxisStep <= AxisStep_enum.STATE_ERROR)) THEN
            (* reset all FB execute inputs we use *)
            MC_Home_0.bExecute := FALSE;
            MC_Stop_0.bExecute := FALSE;
            MC_MoveAbsolute_0.bExecute := FALSE;
			//MC_MoveModuIO_0.Execute := FALSE;
            MC_MoveAdditive_0.bExecute := FALSE;
            //MC_MoveVelocity_0.Execute := FALSE;
            MC_Reset_0.bExecute := FALSE;
            MC_Halt_0.bExecute := FALSE;
			MC_Jog_0.bJogBackward := FALSE;
			MC_Jog_0.bJogForward := FALSE;
			MC_GearIn_0.bExecute := FALSE;
			MC_GearOut_0.bExecute := FALSE;
			MC_GearInPos_0.bExecute := FALSE;
			MC_MoveAbsoluteFork_0.bExecute := FALSE;
			reversDelay.IN := FALSE;

            (* reset user commands *)
            BasicControl.Command.Halt := FALSE;
            BasicControl.Command.Home := FALSE;
            BasicControl.Command.MoveJogPos := FALSE;
            BasicControl.Command.MoveJogNeg := FALSE;
            BasicControl.Command.MoveVelocity := FALSE;
            BasicControl.Command.MoveAbsolute := FALSE;
            BasicControl.Command.MoveAdditive := FALSE;
			BasicControl.Command.DisengageSlave := FALSE;
			BasicControl.Command.StartSlave := FALSE;
			BasicControl.Command.MoveAbsoluteCA := FALSE;
			BasicControl.Command.MoveRelativeCA := FALSE;
			BasicControl.Command.RemoveAxisFromGroup := FALSE;
			BasicControl.Command.AddAxisToGroup := FALSE;
			BasicControl.Command.SwitchTorqueMode := FALSE;
			BasicControl.Command.MoveAbsoluteFork := FALSE;
			BasicControl.Command.ReversingMove := FALSE;
            AxisStep := AxisStep_enum.STATE_STOP;
        END_IF
    END_IF

CASE AxisStep OF

(******************** WAIT *************************)
    AxisStep_enum.STATE_WAIT:  (* STATE: Wait *)
        IF (BasicControl.Command.Power = TRUE) THEN
            AxisStep := AxisStep_enum.STATE_POWER_ON;
        ELSE
            MC_Power_0.bEnable := FALSE;
        END_IF
		uMoveDelay := 0;
        (* reset all FB execute inputs we use *)
        MC_Home_0.bExecute := FALSE;
        MC_Stop_0.bExecute := FALSE;
        MC_MoveAbsolute_0.bExecute := FALSE;
		MC_Jog_0.bJogBackward := FALSE;
		MC_Jog_0.bJogForward := FALSE;
        MC_MoveAdditive_0.bExecute := FALSE;
        MC_Halt_0.bExecute := FALSE;
        MC_Reset_0.bExecute := FALSE;
		MC_GearIn_0.bExecute := FALSE;
		MC_GearOut_0.bExecute := FALSE;
		MC_GearInPos_0.bExecute := FALSE;
		MC_MoveAbsoluteFork_0.bExecute := FALSE;
		reversDelay.IN := FALSE;
		
        (* reset user commands *)
        BasicControl.Command.Stop := FALSE;
        BasicControl.Command.Halt := FALSE;
        BasicControl.Command.Home := FALSE;
        BasicControl.Command.MoveJogPos := FALSE;
        BasicControl.Command.MoveJogNeg := FALSE;
        BasicControl.Command.MoveVelocity := FALSE;
        BasicControl.Command.MoveAbsolute := FALSE;
		BasicControl.Command.MoveAbsoluteCA := FALSE;
		BasicControl.Command.MoveRelativeCA := FALSE;
        BasicControl.Command.MoveAdditive := FALSE;
		BasicControl.Command.StartSlave := FALSE;
		BasicControl.Command.DisengageSlave := FALSE;
		BasicControl.Command.RemoveAxisFromGroup := FALSE;
		BasicControl.Command.AddAxisToGroup := FALSE;
		BasicControl.Command.SwitchTorqueMode := FALSE;
		BasicControl.Command.MoveAbsoluteFork := FALSE;
		BasicControl.Command.ReversingMove := FALSE;

(******************** POWER ON **********************)
    AxisStep_enum.STATE_POWER_ON:  (* STATE: Power on *)
        MC_Power_0.bEnable := TRUE;
        IF (MC_Power_0.bStatus = TRUE) THEN
			IF activeSimulation THEN
            	AxisStep := AxisStep_enum.STATE_READY;
			ELSE
				AxisStep := AxisStep_enum.STATE_HOME;
			END_IF 	
        END_IF
        (* if a power error occured go to error state *)
        IF (MC_Power_0.bError = TRUE) THEN
            BasicStatus.Status.ErrorID := MC_Power_0.nErrorID;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF

(******************** READY **********************)
    AxisStep_enum.STATE_READY:  (* STATE: Waiting for commands *)
        IF (BasicControl.Command.Home = TRUE)THEN
            BasicControl.Command.Home := FALSE;
            AxisStep := AxisStep_enum.STATE_HOME;

        ELSIF (BasicControl.Command.Stop = TRUE) THEN
            AxisStep := AxisStep_enum.STATE_STOP;
		
		ELSIF (BasicControl.Command.MoveAdditive = TRUE) THEN
			BasicControl.Command.MoveAdditive := FALSE;
            AxisStep := AxisStep_enum.STATE_MOVE_ADDITIVE;

        ELSIF (BasicControl.Command.MoveJogPos = TRUE) THEN
            AxisStep := AxisStep_enum.STATE_JOG_POSITIVE;

        ELSIF (BasicControl.Command.MoveJogNeg = TRUE) THEN
            AxisStep := AxisStep_enum.STATE_JOG_NEGATIVE;

        ELSIF (BasicControl.Command.MoveAbsolute = TRUE) THEN
            BasicControl.Command.MoveAbsolute := FALSE;
			IF linetype=3 THEN//环行
				AxisStep := AxisStep_enum.STATE_MOVE_MODUIO;
			ELSE
				AxisStep := AxisStep_enum.STATE_MOVE_ABSOLUTE;
			END_IF
			
			
		ELSIF (BasicControl.Command.MoveAbsoluteFork = TRUE) THEN
            BasicControl.Command.MoveAbsoluteFork := FALSE;
			AxisStep := AxisStep_enum.STATE_MOVE_ABSOLUTE_FORK;

		ELSIF (BasicControl.Command.StartSlave = TRUE) THEN
            BasicControl.Command.StartSlave := FALSE;
			gearType := 2;
            AxisStep := AxisStep_enum.STATE_GEAR_START;
			
		ELSIF (BasicControl.Command.GearInPos = TRUE) THEN
            BasicControl.Command.GearInPos := FALSE;
			gearType := 1;
            AxisStep := AxisStep_enum.STATE_GEAR_IN_POS;
			
		ELSIF (BasicControl.Command.DisengageSlave = TRUE) THEN
            BasicControl.Command.DisengageSlave := FALSE;
            AxisStep := AxisStep_enum.STATE_GEAR_STOP;
            
        ELSIF (BasicControl.Command.Halt = TRUE) THEN
            BasicControl.Command.Halt := FALSE;
            AxisStep := AxisStep_enum.STATE_HALT;
			
		ELSIF (BasicControl.Command.SwitchTorqueMode = TRUE) THEN
             AxisStep := AxisStep_enum.STATE_SWITCH_TO_TORQUE_MODE;
    
		ELSIF (BasicControl.Command.ReversingMove = TRUE) THEN
             AxisStep := AxisStep_enum.STATE_MOVE_POS_START;                   
        END_IF

(******************** HOME **********************)
    AxisStep_enum.STATE_HOME:  (* STATE: start homing process *)
		IF activeSimulation THEN
			MC_Home_0.fPosition := BasicControl.Para.HomePosition;
			vxAxis.stCodToNCParam.nRoadID := BasicControl.Para.SimuRoadID;
		ELSE
			MC_Home_0.fPosition := BasicStatus.Status.ActPosition;	
		END_IF
        MC_Home_0.bExecute := TRUE;
        IF (MC_Home_0.bDone = TRUE) THEN
            MC_Home_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_READY;
        END_IF
        (* if a homing error occured go to error state *)
        IF (MC_Home_0.bError = TRUE) THEN
            MC_Home_0.bExecute := FALSE;
            BasicStatus.Status.ErrorID := MC_Home_0.nErrorID;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF
		

        
(***********************HALT_MOVEMENT***************************)
    AxisStep_enum.STATE_HALT:   (* STATE: Halt movement *)
        MC_Halt_0.fDeceleration := BasicControl.Para.Deceleration;
        MC_Halt_0.bExecute := TRUE;
        IF (MC_Halt_0.bDone = TRUE) THEN
            MC_Halt_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_READY;        
        END_IF
        (* check if error occured *)
        IF (MC_Halt_0.bError = TRUE) THEN
            BasicStatus.Status.ErrorID := MC_Halt_0.nErrorID;
            MC_Halt_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF                                         

(*********************** STOP MOVEMENT *************************)
    AxisStep_enum.STATE_STOP:  (* STATE: Stop movement *)
       	MC_Stop_0.fDeceleration := BasicControl.Para.StopDec;
        MC_Stop_0.bExecute := TRUE;
        (* if axis is stopped go to ready state *)
        IF ((MC_Stop_0.bDone = TRUE) AND (BasicControl.Command.Stop = FALSE)) THEN
            MC_Stop_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_READY;
        END_IF
        (* check if error occured *)
        IF (MC_Stop_0.bError = TRUE) THEN
            BasicStatus.Status.ErrorID := MC_Stop_0.nErrorID;
            MC_Stop_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF

(******************** START JOG MOVEMENT POSITVE **********************)
    AxisStep_enum.STATE_JOG_POSITIVE:  (* STATE: Start jog movement in positive direction *)
		IF PDisabled  THEN 
			MC_Jog_0.bJogForward := FALSE;
			AxisStep := AxisStep_enum.STATE_READY;
		ELSE
			MC_Jog_0.bJogForward := TRUE;
		END_IF
		
        MC_Jog_0.fVelocity      := BasicControl.Para.JogVelocity;
        MC_Jog_0.fAcceleration  := BasicControl.Para.Acceleration;
        MC_Jog_0.fDeceleration  := BasicControl.Para.Deceleration;
        MC_Jog_0.fGap     		:= BasicControl.Para.Gap;
        IF (BasicControl.Command.MoveJogPos = FALSE) THEN
            MC_Jog_0.bJogForward := FALSE;
            AxisStep := AxisStep_enum.STATE_READY;
        END_IF
        (* check if error occured *)
        IF (MC_Jog_0.bError = TRUE) THEN
            BasicStatus.Status.ErrorID := MC_Jog_0.nErrorID;
            MC_Jog_0.bJogForward := FALSE;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF

(******************** START JOG MOVEMENT NEGATIVE **********************)
    AxisStep_enum.STATE_JOG_NEGATIVE:  (* STATE: Start jog movement in negative direction *)
		IF NDisabled  THEN 
			MC_Jog_0.bJogBackward := FALSE;
			AxisStep := AxisStep_enum.STATE_READY;
		ELSE
			MC_Jog_0.bJogBackward := TRUE;
			
		END_IF
       
        MC_Jog_0.fVelocity      := BasicControl.Para.JogVelocity;
        MC_Jog_0.fAcceleration  := BasicControl.Para.Acceleration;
        MC_Jog_0.fDeceleration  := BasicControl.Para.Deceleration;
        MC_Jog_0.fGap     		:= BasicControl.Para.Gap;
        IF (BasicControl.Command.MoveJogNeg = FALSE) THEN
            MC_Jog_0.bJogBackward := FALSE;
            AxisStep := AxisStep_enum.STATE_READY;
        END_IF
        (* check if error occured *)
        IF (MC_Jog_0.bError = TRUE) THEN
            BasicStatus.Status.ErrorID := MC_Jog_0.nErrorID;
            MC_Jog_0.bJogBackward := FALSE;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF

(******************** START ABSOLUTE MOVEMENT **********************)
     AxisStep_enum.STATE_MOVE_ABSOLUTE:  (* STATE: Start absolute movement *)
	 	MC_MoveAbsolute_0.fPosition      := BasicControl.Para.Postion;	
		IF (NDisabled AND BasicControl.Para.Postion   < BasicStatus.Status.ActPosition)
			OR (PDisabled AND BasicControl.Para.Postion   > BasicStatus.Status.ActPosition) THEN 
			
			MC_MoveAbsolute_0.bExecute := FALSE;
			AxisStep := AxisStep_enum.STATE_READY;
		ELSE
			MC_MoveAbsolute_0.bExecute := TRUE;
			
		END_IF
	
		
		MC_MoveAbsolute_0.fVelocity      := BasicControl.Para.Velocity;
        MC_MoveAbsolute_0.fAcceleration  := BasicControl.Para.Acceleration;
        MC_MoveAbsolute_0.fDeceleration  := BasicControl.Para.Deceleration;
		MC_MoveAbsolute_0.fJerk          := BasicControl.Para.Acceleration*10;
		MC_MoveAbsolute_0.fGap           := BasicControl.Para.Gap;
        
        (* check if commanded position is reached *)
		MC_MoveAbsolute_0(stAxis:=vxAxis);
        IF (BasicControl.Command.Halt) THEN
            BasicControl.Command.Halt := FALSE;
            MC_MoveAbsolute_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_HALT;
        ELSIF (MC_MoveAbsolute_0.bBusy = TRUE) THEN
            MC_MoveAbsolute_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_READY;
        END_IF
        (* check if error occured *)
        IF (MC_MoveAbsolute_0.bError = TRUE) THEN
            BasicStatus.Status.ErrorID := MC_MoveAbsolute_0.nErrorID;
            MC_MoveAbsolute_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF
		
(******************** START ModuIO MOVEMENT **********************)
     AxisStep_enum.STATE_MOVE_MODUIO:  (* STATE: Start absolute movement *)
	 	MC_MoveModuPos_0.fPosition      := BasicControl.Para.Postion;	
		MC_MoveModuPos_0.bExecute := TRUE;
		MC_MoveModuPos_0.fVelocity      := BasicControl.Para.Velocity;
        MC_MoveModuPos_0.fAcceleration  := BasicControl.Para.Acceleration;
        MC_MoveModuPos_0.fDeceleration  := BasicControl.Para.Deceleration;
		MC_MoveModuPos_0.fJerk          := BasicControl.Para.Acceleration*10;
		MC_MoveModuPos_0.fGap           := BasicControl.Para.Gap;
		IF BasicControl.Para.Direction = 1 THEN
			MC_MoveModuPos_0.eDirection     := 1;
		ELSIF BasicControl.Para.Direction = 3 THEN
			MC_MoveModuPos_0.eDirection     := 3;
		END_IF
        
        (* check if commanded position is reached *)
		MC_MoveModuPos_0(stAxis:=vxAxis);
        IF (BasicControl.Command.Halt) THEN
            BasicControl.Command.Halt := FALSE;
            MC_MoveModuPos_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_HALT;
        ELSIF (MC_MoveModuPos_0.bBusy = TRUE) THEN
            MC_MoveModuPos_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_READY;
        END_IF
        (* check if error occured *)
        IF (MC_MoveModuPos_0.bError = TRUE) THEN
            BasicStatus.Status.ErrorID := MC_MoveModuPos_0.nErrorID;
            MC_MoveModuPos_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF
		
(******************** START ABSOLUTE MOVEMENT **********************)
     AxisStep_enum.STATE_MOVE_ABSOLUTE_FORK:  (* STATE: Start absolute movement *)
		MC_MoveAbsoluteFork_0.stRoad1_Param.nRoadID:= BasicControl.Para.RoadID1;
		MC_MoveAbsoluteFork_0.stRoad1_Param.fStartPosition := BasicStatus.Status.ActPosition;
		MC_MoveAbsoluteFork_0.stRoad1_Param.fEndPosition := BasicControl.Para.RoadEndPos1;
		MC_MoveAbsoluteFork_0.stRoad2_Param.nRoadID := BasicControl.Para.RoadID2;
		MC_MoveAbsoluteFork_0.stRoad2_Param.fStartPosition := BasicControl.Para.RoadStartPos2;
		MC_MoveAbsoluteFork_0.stRoad2_Param.fEndPosition := BasicControl.Para.RoadEndPos2;
		MC_MoveAbsoluteFork_0.fVelocity      := BasicControl.Para.Velocity;
        MC_MoveAbsoluteFork_0.fAcceleration  := BasicControl.Para.Acceleration;
        MC_MoveAbsoluteFork_0.fDeceleration  := BasicControl.Para.Deceleration;
	//	MC_MoveAbsoluteFork_0.fGap           := BasicControl.Para.Gap;
        MC_MoveAbsoluteFork_0.bExecute := TRUE;
        (* check if commanded position is reached *)
        IF (BasicControl.Command.Halt) THEN
            BasicControl.Command.Halt := FALSE;
            MC_MoveAbsoluteFork_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_HALT;
        ELSIF (MC_MoveAbsoluteFork_0.bBusy = TRUE) THEN
            MC_MoveAbsoluteFork_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_READY;
        END_IF
        (* check if error occured *)
        IF (MC_MoveAbsoluteFork_0.bError = TRUE) THEN
            BasicStatus.Status.ErrorID := MC_MoveAbsoluteFork_0.nErrorID;
            MC_MoveAbsoluteFork_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF
(******************** SWITCH TO TORQUE MODE **********************)		
	AxisStep_enum.STATE_SWITCH_TO_TORQUE_MODE:
		MC_SetControllerMode_0.bExecute := TRUE;
		MC_SetControllerMode_0.eControlMode := E_ControlMode.CONTROLLER_MODE_TORQUE;
		IF MC_SetControllerMode_0.bDone THEN
			oldToruqe := 65535;
			MC_SetControllerMode_0.bExecute := FALSE;
			AxisStep := AxisStep_enum.STATE_TORQUE_MODE;
		END_IF
		
		 IF (MC_SetControllerMode_0.bError = TRUE) THEN
            BasicStatus.Status.ErrorID := MC_SetControllerMode_0.nErrorID;
            MC_SetControllerMode_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF
		
(******************** START TORQUE MODE **********************)
     AxisStep_enum.STATE_TORQUE_MODE:  (* STATE: Start absolute movement *)
	 	IF oldToruqe < BasicControl.Para.Toqrque -1 OR oldToruqe > BasicControl.Para.Toqrque +1 THEN
			MC_TorqueControl_0.bExecute := TRUE;
			BasicStatus.Status.MonitorStatus.0 := FALSE;//转矩未到达
		END_IF
	 	
		MC_TorqueControl_0.fTorque := BasicControl.Para.Toqrque;
		MC_TorqueControl_0.fTorqueRamp := 0;
		MC_TorqueControl_0.fVelocity := BasicControl.Para.Velocity;
		
		IF MC_TorqueControl_0.bBusy THEN
			oldToruqe := BasicControl.Para.Toqrque;
			MC_TorqueControl_0.bExecute := FALSE;
		END_IF
		
		IF MC_TorqueControl_0.bInTorque THEN
			BasicStatus.Status.MonitorStatus.0 := TRUE; //转矩到达
		END_IF
		
		IF (NOT BasicControl.Command.SwitchTorqueMode) THEN
			MC_TorqueControl_0.bExecute := FALSE;
			AxisStep := AxisStep_enum.STATE_SWITCH_TO_POSITION_MODE;
		END_IF 
		
		 (* check if error occured *)
        IF (MC_TorqueControl_0.bError = TRUE) THEN
            BasicStatus.Status.ErrorID := MC_TorqueControl_0.nErrorID;
            MC_TorqueControl_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF
(******************** SWITCH TO POSITION MODE **********************)		
	AxisStep_enum.STATE_SWITCH_TO_POSITION_MODE:
		MC_SetControllerMode_0.bExecute := TRUE;
		MC_SetControllerMode_0.eControlMode := E_ControlMode.CONTROLLER_MODE_POSITION;
		IF MC_SetControllerMode_0.bDone THEN
			MC_SetControllerMode_0.bExecute := FALSE;
			AxisStep := AxisStep_enum.STATE_READY;
		END_IF
		
		 IF (MC_SetControllerMode_0.bError = TRUE) THEN
            BasicStatus.Status.ErrorID := MC_SetControllerMode_0.nErrorID;
            MC_SetControllerMode_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF

(******************** START ADDITIVE MOVEMENT **********************)
    AxisStep_enum.STATE_MOVE_ADDITIVE:  (* STATE: Start additive movement *)
		IF (NDisabled AND BasicControl.Para.Distance   < 0)
			OR (PDisabled AND BasicControl.Para.Distance   >0) THEN 
			
			MC_MoveAdditive_0.bExecute := FALSE;
			AxisStep := AxisStep_enum.STATE_READY;
		ELSE
			MC_MoveAdditive_0.bExecute := TRUE;
		END_IF
		MC_MoveAdditive_0.fDistance      := BasicControl.Para.Distance;
		MC_MoveAdditive_0.fGap           := BasicControl.Para.Gap;
        MC_MoveAdditive_0.fVelocity      := BasicControl.Para.Velocity;
        MC_MoveAdditive_0.fAcceleration  := BasicControl.Para.Acceleration;
        MC_MoveAdditive_0.fDeceleration  := BasicControl.Para.Deceleration;
        (* check if commanded distance is reached *)
        IF (BasicControl.Command.Halt) THEN
            BasicControl.Command.Halt := FALSE;
            MC_MoveAdditive_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_HALT;
        ELSIF (MC_MoveAdditive_0.bBusy = TRUE) THEN
            MC_MoveAdditive_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_READY;
        END_IF
        (* check if error occured *)
        IF (MC_MoveAdditive_0.bError = TRUE) THEN
            BasicStatus.Status.ErrorID := MC_MoveAdditive_0.nErrorID;
            MC_MoveAdditive_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF
		
(******************** START ADDITIVE MOVEMENT **********************)
   (* AxisStep_enum.STATE_MOVE_ADDITIVE_CA:  (* STATE: Start additive movement *)
		MC_MoveRelativeCA_0.Distance      := BasicControl.Para.Distance;
        MC_MoveRelativeCA_0.Velocity      := BasicControl.Para.Velocity;
        MC_MoveRelativeCA_0.Acceleration  := BasicControl.Para.Acceleration;
        MC_MoveRelativeCA_0.Deceleration  := BasicControl.Para.Deceleration;
		MC_MoveRelativeCA_0.Gap  		  := BasicControl.Para.Gap;
        MC_MoveRelativeCA_0.Execute := TRUE;
        (* check if commanded distance is reached *)
        IF (BasicControl.Command.Halt) THEN
            BasicControl.Command.Halt := FALSE;
            MC_MoveRelativeCA_0.Execute := FALSE;
            AxisStep := AxisStep_enum.STATE_HALT;
        ELSIF (MC_MoveAdditive_0.Done = TRUE) THEN
            MC_MoveRelativeCA_0.Execute := FALSE;
            AxisStep := AxisStep_enum.STATE_READY;
        END_IF
        (* check if error occured *)
        IF (MC_MoveRelativeCA_0.Error = TRUE) THEN
            BasicStatus.Status.ErrorID := MC_MoveRelativeCA_0.ErrorID;
            MC_MoveRelativeCA_0.Execute := FALSE;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF*)

(******************** START VELOCITY MOVEMENT **********************)
   (* AxisStep_enum.STATE_MOVE_VELOCITY:  (* STATE: Start velocity movement *)
		MC_MoveVelocity_0.Velocity := BasicControl.Para.Velocity;
        MC_MoveVelocity_0.Acceleration  := BasicControl.Para.Acceleration;
        MC_MoveVelocity_0.Deceleration  := BasicControl.Para.Deceleration;
        MC_MoveVelocity_0.Execute := TRUE;
        (* check if commanded velocity is reached *)
        IF (BasicControl.Command.Halt) THEN
            BasicControl.Command.Halt := FALSE;
            MC_MoveVelocity_0.Execute := FALSE;
            AxisStep := AxisStep_enum.STATE_HALT;
        ELSIF (MC_MoveVelocity_0.InVelocity = TRUE) THEN
            MC_MoveVelocity_0.Execute := FALSE;
            AxisStep := AxisStep_enum.STATE_READY;
        END_IF
        (* check if error occured *)
        IF (MC_MoveVelocity_0.Error = TRUE) THEN
            BasicStatus.Status.ErrorID := MC_MoveVelocity_0.ErrorID;
            MC_MoveVelocity_0.Execute := FALSE;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF*)
(******************** START GEAR MOVEMENT **********************)
    AxisStep_enum.STATE_GEAR_START: (* STATE: Start electronic gear coupling *)
        MC_GearIn_0.nRatioNumerator  := 1;
        MC_GearIn_0.nRatioDenominator:= 1;
        MC_GearIn_0.fAcceleration    := BasicControl.Para.Acceleration;
        MC_GearIn_0.fDeceleration    := BasicControl.Para.Deceleration;
        MC_GearIn_0.bExecute := TRUE;
        (* wait for gear stop *)
        IF (BasicControl.Command.Halt) THEN
            BasicControl.Command.Halt := FALSE;
            MC_GearIn_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_HALT;
        ELSIF (BasicControl.Command.DisengageSlave = TRUE) THEN
            BasicControl.Command.DisengageSlave := FALSE;
            MC_GearIn_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_GEAR_STOP;
        END_IF
		
        (* check if error occured *)
        IF (MC_GearIn_0.bError = TRUE) THEN
            BasicStatus.Status.ErrorID := MC_GearIn_0.nErrorID;
            MC_GearIn_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF
		
	 AxisStep_enum.STATE_GEAR_IN_POS: (* STATE: Start electronic gear coupling *)
        MC_GearInPos_0.nRatioNumerator  := 1;
        MC_GearInPos_0.nRatioDenominator:= 1;
        MC_GearInPos_0.fAcceleration    := BasicControl.Para.Acceleration;
        MC_GearInPos_0.fDeceleration    := BasicControl.Para.Deceleration;
		MC_GearInPos_0.fGap             := BasicControl.Para.Gap;
		//MC_GearInPos_0.fMasterStartDistance :=
	//	MC_GearInPos_0.fMasterSyncPosition := 
	//	MC_GearInPos_0.fSlaveSyncPosition := 
		MC_GearInPos_0.fVelocity := BasicControl.Para.Velocity;
		MC_GearInPos_0.fPosition := BasicControl.Para.Postion;
        MC_GearInPos_0.bExecute := TRUE;
        (* wait for gear stop *)
        IF (BasicControl.Command.Halt) THEN
            BasicControl.Command.Halt := FALSE;
            MC_GearInPos_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_HALT;
        ELSIF (BasicControl.Command.DisengageSlave = TRUE) THEN
            BasicControl.Command.DisengageSlave := FALSE;
            MC_GearInPos_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_GEAR_STOP;
        END_IF
		
        (* check if error occured *)
        IF (MC_GearInPos_0.bError = TRUE) THEN
            BasicStatus.Status.ErrorID := MC_GearInPos_0.nErrorID;
            MC_GearInPos_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF


(******************** STOP GEAR MOVEMENT **********************)
    AxisStep_enum.STATE_GEAR_STOP: (* STATE: Stop electronic gear coupling *)
		IF gearType = 1 THEN
				MC_GearOut_0.bExecute := TRUE;
			(* check if coupling is stopped *)
			IF (MC_GearOut_0.bDone = TRUE) THEN
				MC_GearOut_0.bExecute := FALSE;
				AxisStep := AxisStep_enum.STATE_READY;
			END_IF
			(* check if error occured *)
			IF (MC_GearOut_0.bError = TRUE) THEN
				BasicStatus.Status.ErrorID := MC_GearOut_0.nErrorID;
				MC_GearOut_0.bExecute := FALSE;
				AxisStep := AxisStep_enum.STATE_ERROR;
			END_IF
			
		ELSIF gearType = 2 THEN
				MC_GearOut_1.bExecute := TRUE;
			(* check if coupling is stopped *)
			IF (MC_GearOut_1.bDone = TRUE) THEN
				MC_GearOut_1.bExecute := FALSE;
				AxisStep := AxisStep_enum.STATE_READY;
			END_IF
			(* check if error occured *)
			IF (MC_GearOut_1.bError = TRUE) THEN
				BasicStatus.Status.ErrorID := MC_GearOut_1.nErrorID;
				MC_GearOut_1.bExecute := FALSE;
				AxisStep := AxisStep_enum.STATE_ERROR;
			END_IF
 
		END_IF
(******************** REVERSING MOVEMENT **********************)
	AxisStep_enum.STATE_MOVE_POS_START:
		reversDelay.IN := FALSE;
		MC_MoveAbsolute_0.fPosition      := BasicControl.Para.RoadStartPos1;
		IF (NDisabled AND BasicControl.Para.RoadStartPos1   < BasicStatus.Status.ActPosition)
			OR (PDisabled AND BasicControl.Para.RoadStartPos1   > BasicStatus.Status.ActPosition) 
			OR (NDisabled AND BasicControl.Para.RoadEndPos1   < BasicStatus.Status.ActPosition)
            OR (PDisabled AND BasicControl.Para.RoadEndPos1   > BasicStatus.Status.ActPosition) THEN 
			BasicControl.Command.ReversingMove := FALSE;
			MC_MoveAbsolute_0.bExecute := FALSE;
			AxisStep := AxisStep_enum.STATE_READY;
		ELSE
			MC_MoveAbsolute_0.bExecute := TRUE;
		END_IF
		
		
		MC_MoveAbsolute_0.fVelocity      := BasicControl.Para.Velocity;
        MC_MoveAbsolute_0.fAcceleration  := BasicControl.Para.Acceleration;
        MC_MoveAbsolute_0.fDeceleration  := BasicControl.Para.Deceleration;
		MC_MoveAbsolute_0.fJerk          := BasicControl.Para.Jerk;
		MC_MoveAbsolute_0.fGap           := BasicControl.Para.Gap;
        
        (* check if commanded position is reached *)
		MC_MoveAbsolute_0(stAxis:=vxAxis);
        IF (MC_MoveAbsolute_0.bBusy = TRUE) THEN
            MC_MoveAbsolute_0.bExecute := FALSE;
			revers_state := 1;
            AxisStep := AxisStep_enum.STATE_MOVE_WAIT_INPOS;
        END_IF
        (* check if error occured *)
        IF (MC_MoveAbsolute_0.bError = TRUE) THEN
            BasicStatus.Status.ErrorID := MC_MoveAbsolute_0.nErrorID;
            MC_MoveAbsolute_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF
		
		
	AxisStep_enum.STATE_MOVE_POS_END:
		reversDelay.IN := FALSE;
		MC_MoveAbsolute_0.fPosition      := BasicControl.Para.RoadStartPos2;
		MC_MoveAbsolute_0.bExecute := TRUE;
		MC_MoveAbsolute_0.fVelocity      := BasicControl.Para.Velocity;
        MC_MoveAbsolute_0.fAcceleration  := BasicControl.Para.Acceleration;
        MC_MoveAbsolute_0.fDeceleration  := BasicControl.Para.Deceleration;
		MC_MoveAbsolute_0.fJerk          := BasicControl.Para.Jerk;
		MC_MoveAbsolute_0.fGap           := BasicControl.Para.Gap;
        
        (* check if commanded position is reached *)
		MC_MoveAbsolute_0(stAxis:=vxAxis);
        IF (MC_MoveAbsolute_0.bBusy = TRUE) THEN
            MC_MoveAbsolute_0.bExecute := FALSE;
			revers_state := 2;
            AxisStep := AxisStep_enum.STATE_MOVE_WAIT_INPOS;
        END_IF
        (* check if error occured *)
        IF (MC_MoveAbsolute_0.bError = TRUE) THEN
            BasicStatus.Status.ErrorID := MC_MoveAbsolute_0.nErrorID;
            MC_MoveAbsolute_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF
		
AxisStep_enum.STATE_MOVE_WAIT_INPOS:
	IF revers_state = 1 THEN
		IF BasicStatus.Status.ActPosition > BasicControl.Para.RoadStartPos1-1000 AND 
			BasicStatus.Status.ActPosition < BasicControl.Para.RoadStartPos1 + 1000 AND
			ABS(BasicStatus.Status.ActVelocity) < 50000 THEN
			
			AxisStep := AxisStep_enum.STATE_MOVE_IDlE;
		END_IF
		
	ELSIF revers_state = 2 THEN
		IF BasicStatus.Status.ActPosition > BasicControl.Para.RoadStartPos2-1000 AND 
			BasicStatus.Status.ActPosition < BasicControl.Para.RoadStartPos2 + 1000 AND
			ABS(BasicStatus.Status.ActVelocity) < 50000 THEN
		
			AxisStep := AxisStep_enum.STATE_MOVE_IDlE;
		END_IF
	END_IF
	
AxisStep_enum.STATE_MOVE_IDlE:
	reversDelay.PT := BasicControl.Para.IdleTime*T#1MS;
	reversDelay.IN := TRUE;
	IF reversDelay.Q AND revers_state = 1 THEN
		AxisStep := AxisStep_enum.STATE_MOVE_POS_END;
	ELSIF	reversDelay.Q AND revers_state = 2 THEN
		AxisStep := AxisStep_enum.STATE_MOVE_POS_START;
	END_IF

(******************** FB-ERROR OCCURED *************************)
    AxisStep_enum.STATE_ERROR:  (* STATE: Error *)
        (* check if FB indicates an axis error *)
		BasicControl.Command.Power := FALSE;
		MC_Power_0.bEnable := FALSE;
		IF (BasicControl.Command.ErrorAcknowledge = TRUE) THEN
            BasicControl.Command.ErrorAcknowledge := FALSE;
            BasicStatus.Status.ErrorID := 0;
			AxisStep := AxisStep_enum.STATE_ERROR_RESET;
		END_IF


(******************** RESET DONE *************************)
    AxisStep_enum.STATE_ERROR_RESET:  (* STATE: Wait for reset done *)
        MC_Reset_0.bExecute := TRUE;
        (* reset MC_Power.Enable if this FB is in Error*)
        IF (MC_Power_0.bError = TRUE) THEN
            MC_Power_0.bEnable := FALSE;
        END_IF
        IF(MC_Reset_0.bDone = TRUE) THEN
            MC_Reset_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_WAIT;
        ELSIF(MC_Reset_0.bError = TRUE) THEN
            MC_Reset_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_ERROR;                    
        END_IF
(******************** SEQUENCE END *************************)
END_CASE
BasicStatus.Status.AxisStep := AxisStep;
(***************************************************************
        Function Block Calls
*)

(************************** MC_POWER ****************************)
MC_Power_0(stAxis:=vxAxis,bEnableNegative := TRUE,bEnablePositive :=TRUE);
(************************** MC_HOME *****************************)
MC_Home_0(stAxis:=vxAxis);
(********************** MC_MOVEABSOLUTE *************************)
MC_MoveAbsolute_0(stAxis:=vxAxis);
MC_MoveAbsoluteFork_0(stAxis:=vxAxis);
MC_MoveModuPos_0(stAxis:=vxAxis);
//MC_MoveAbsoluteCA_0(Axis:=vxAxis);
(********************** MC_MOVEMODUIO *************************)
//MC_MoveModuIO_0(Axis:=vxAxis);
(********************** MC_MOVEADDITIVE *************************)
MC_MoveAdditive_0(stAxis:=vxAxis);
//MC_MoveRelativeCA_0(Axis:=vxAxis);
(********************** MC_MOVEVELOCITY *************************)
//MC_MoveVelocity_0(Axis:=vxAxis);
(************************** MC_STOP *****************************)
MC_Stop_0(stAxis:=vxAxis);
(***************************MC_HALT******************************)
MC_Halt_0(stAxis:=vxAxis);
(************************** MC_RESET ****************************)
MC_Reset_0(stAxis:=vxAxis);
(************************** MC_Jog ****************************)
MC_Jog_0(stAxis:=vxAxis);
(************************** MC_AddGrp ****************************)
//MC_addAxisToGrp_0(AxesGroup:=grp,Axis:=vxAxis);
(************************** MC_AddGrp ****************************)
//MC_removeAxisToGrp_0(AxesGroup:=grp);
(************************** MC_GearIN ****************************)
MC_GearIn_0(stMasterAxis:=masterAxis,stSlaveAxis :=vxAxis);
(************************** MC_GearIN ****************************)
MC_GearOut_0(stSlaveAxis :=vxAxis);
//MC_GearOut_1(stSlaveAxis :=vxAxis,aRoadRef := control.aRoadRef);
(************************** MC_GearINPos ****************************)
MC_GearInPos_0(stMasterAxis:=masterAxis,stSlaveAxis :=vxAxis);
(************************** MC_TorqueControl ****************************)
MC_TorqueControl_0(stAxis:=vxAxis);
(************************** MC_SetControllerMode ****************************)
MC_SetControllerMode_0(stAxis:=vxAxis);

reversDelay();



