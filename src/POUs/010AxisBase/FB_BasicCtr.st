// PATH: _root/Device/Plc Logic/Application/POUs/010AxisBase/FB_BasicCtr
// === DECLARATION ===
FUNCTION_BLOCK FB_BasicCtr
VAR_INPUT
	PhasingActive: BOOL;
	HomeActive: BOOL;
END_VAR
VAR_IN_OUT
	BasicControl : basic_typ;
	BasicStatus : basic_feedback_typ;
	vxAxis: St_Axis;
END_VAR

VAR
	wMoveStatus : WORD;
	uMoveDelay : UINT;
	AxisStep : AxisStep_enum;
	MC_Home_0 : FTS_MCHome; (*Function Block*)
	MC_MoveAbsolute_0 : FTS_MCMoveAbsolute_Std; (*Function Block*)
//	MC_MoveModuIO_0 : Tc2_MC2.MC_MoveModulo; (*Function Block*)
	MC_MoveAdditive_0 : FTS_MCMoveAdditive_Std; (*Function Block*)
	MC_MoveVelocity_0 : FTS_MCMoveVelocity_Std; (*Function Block*)
	MC_Jog_0: FTS_MCJog_Std;
	MC_Power_0 : FTS_MCPower; (*Function Block*)
	MC_Reset_0 : FTS_MCReset; (*Function Block*)
	MC_Stop_0 : FTS_MCStop; (*Function Block*)
	MC_ReadStatus_0 : FTS_MCStateUpdate;
END_VAR


// === IMPLEMENTATION ===
MC_ReadStatus_0(stAxis := vxAxis,bExecute := TRUE);
BasicStatus.AxisState.Disabled             := vxAxis.stAxisStatus.bDisabled;
BasicStatus.AxisState.StandStill           := vxAxis.stAxisStatus.bStandStill;
BasicStatus.AxisState.Stopping             := vxAxis.stAxisStatus.bStopping;
BasicStatus.AxisState.Homing               := vxAxis.stAxisStatus.bHoming;
BasicStatus.AxisState.DiscreteMotion       := vxAxis.stAxisStatus.bDiscreteMotion;
BasicStatus.AxisState.ContinuousMotion     := vxAxis.stAxisStatus.bContinuousMotion;
BasicStatus.AxisState.SynchronizedMotion   := vxAxis.stAxisStatus.bSynchronizedMotion;
BasicStatus.AxisState.ErrorStop            := vxAxis.stAxisStatus.bErrorStop;
IF vxAxis.stAxisStatus.nErrorId <>0 THEN
	BasicStatus.Status.ErrorID             := vxAxis.stAxisStatus.nErrorId;//优先显示NC轴的报警
END_IF



IF BasicStatus.Status.ErrorID <> 0 AND AxisStep < AxisStep_enum.STATE_ERROR THEN
	AxisStep := AxisStep_enum.STATE_ERROR;
ELSIF BasicControl.Command.Power = FALSE AND BasicStatus.Status.ErrorID = 0 THEN
	BasicControl.Command.ErrorAcknowledge := FALSE;
	AxisStep := AxisStep_enum.STATE_WAIT;
END_IF


IF PhasingActive THEN
	BasicStatus.Status.MonitorStatus.12 := TRUE; 
ELSE
	BasicStatus.Status.MonitorStatus.12 := FALSE; 
END_IF

(* central monitoring OF stop command attains a shorter reaction TIME in CASE OF emergency stop *)
(******************CHECK FOR STOP COMMAND************************)
    IF (BasicControl.Command.Stop = TRUE) THEN
        IF ((AxisStep >= AxisStep_enum.STATE_HOME) AND (AxisStep <= AxisStep_enum.STATE_ERROR)) THEN
            (* reset all FB execute inputs we use *)
            MC_Home_0.bExecute := FALSE;
            MC_Stop_0.bExecute := FALSE;
            MC_MoveAbsolute_0.bExecute := FALSE;
            MC_MoveAdditive_0.bExecute := FALSE;
            MC_MoveVelocity_0.bExecute := FALSE;
            MC_Reset_0.bExecute := FALSE;
			MC_Jog_0.bJogBackward := FALSE;
			MC_Jog_0.bJogForward := FALSE;
   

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
			BasicStatus.Status.MonitorStatus.13 := FALSE;
            AxisStep := AxisStep_enum.STATE_STOP;
        END_IF
    END_IF

CASE AxisStep OF

(******************** WAIT *************************)
    AxisStep_enum.STATE_WAIT:  (* STATE: Wait *)
		BasicStatus.Status.MonitorStatus.15 := FALSE;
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
        MC_MoveAdditive_0.bExecute := FALSE;
        MC_MoveVelocity_0.bExecute := FALSE;
        MC_Reset_0.bExecute := FALSE;
		MC_Jog_0.bJogBackward := FALSE;
		MC_Jog_0.bJogForward := FALSE;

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
		BasicStatus.Status.MonitorStatus.13 := FALSE;


(******************** POWER ON **********************)
    AxisStep_enum.STATE_POWER_ON:  (* STATE: Power on *)
        MC_Power_0.bEnable := TRUE;
		IF NOT(HomeActive) THEN
			BasicStatus.Status.MonitorStatus.14 := TRUE;
		END_IF
        IF (MC_Power_0.bStatus = TRUE) THEN
			IF NOT BasicStatus.Status.MonitorStatus.14 THEN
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
			IF HomeActive THEN
				BasicStatus.Status.MonitorStatus.13 := TRUE;//402回零指令
				BasicStatus.Status.MonitorStatus.14 := FALSE;
				BasicStatus.Status.MonitorStatus.15 := FALSE;
			END_IF
            AxisStep := AxisStep_enum.STATE_HOME;

        ELSIF (BasicControl.Command.Stop = TRUE) THEN
            AxisStep := AxisStep_enum.STATE_STOP;

        ELSIF (BasicControl.Command.MoveJogPos = TRUE) THEN
            AxisStep := AxisStep_enum.STATE_JOG_POSITIVE;

        ELSIF (BasicControl.Command.MoveJogNeg = TRUE) THEN
            AxisStep := AxisStep_enum.STATE_JOG_NEGATIVE;

        ELSIF (BasicControl.Command.MoveAbsolute = TRUE) THEN
            BasicControl.Command.MoveAbsolute := FALSE;
			AxisStep := AxisStep_enum.STATE_MOVE_ABSOLUTE;
			
        ELSIF (BasicControl.Command.MoveAdditive = TRUE) THEN
            BasicControl.Command.MoveAdditive := FALSE;
            AxisStep := AxisStep_enum.STATE_MOVE_ADDITIVE;


        ELSIF (BasicControl.Command.MoveVelocity = TRUE) THEN
            BasicControl.Command.MoveVelocity := FALSE;
            AxisStep := AxisStep_enum.STATE_MOVE_VELOCITY;
	
			
		END_IF

(******************** HOME **********************)
    AxisStep_enum.STATE_HOME:  (* STATE: start homing process *)
		IF control.SimulationMode THEN
			MC_Home_0.fPosition := BasicControl.Para.HomePosition;
		ELSE
			MC_Home_0.fPosition := BasicStatus.Status.ActPosition;	
		END_IF
		IF NOT HomeActive THEN
			MC_Home_0.bExecute := TRUE;//接驳线完成回零的状态
		ELSE
			MC_Home_0.bExecute := BasicStatus.Status.MonitorStatus.14;//接驳线完成回零的状态
		END_IF
     
        
        IF (MC_Home_0.bDone = TRUE) THEN
            MC_Home_0.bExecute := FALSE;
			BasicStatus.Status.MonitorStatus.15 := TRUE;
			IF HomeActive THEN
				BasicStatus.Status.MonitorStatus.13 := FALSE;
			END_IF 
            AxisStep := AxisStep_enum.STATE_READY;
        END_IF
        (* if a homing error occured go to error state *)
        IF (MC_Home_0.bError = TRUE) THEN
            MC_Home_0.bExecute := FALSE;
			BasicStatus.Status.MonitorStatus.13 := FALSE;
            BasicStatus.Status.ErrorID := MC_Home_0.nErrorID;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF
        
               

(*********************** STOP MOVEMENT *************************)
    AxisStep_enum.STATE_STOP:  (* STATE: Stop movement *)
       	MC_Stop_0.fDeceleration := BasicControl.Para.StopDec;
        MC_Stop_0.bExecute := TRUE;
		MC_Stop_0.fJerk := 10000000;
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
	 	MC_Jog_0.bJogForward := TRUE;
        MC_Jog_0.fVelocity      := BasicControl.Para.JogVelocity;
        MC_Jog_0.fAcceleration  := BasicControl.Para.Acceleration;
        MC_Jog_0.fDeceleration  := BasicControl.Para.Deceleration;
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
		MC_Jog_0.bJogBackward := TRUE;
       	MC_Jog_0.fVelocity      := BasicControl.Para.JogVelocity;
        MC_Jog_0.fAcceleration  := BasicControl.Para.Acceleration;
        MC_Jog_0.fDeceleration  := BasicControl.Para.Deceleration;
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
		MC_MoveAbsolute_0.fVelocity      := BasicControl.Para.Velocity;
        MC_MoveAbsolute_0.fAcceleration  := BasicControl.Para.Acceleration;
        MC_MoveAbsolute_0.fDeceleration  := BasicControl.Para.Deceleration;
		MC_MoveAbsolute_0.fJerk          := BasicControl.Para.Acceleration*10;
        MC_MoveAbsolute_0.bExecute := TRUE;
		IF (BasicControl.Para.Direction=1)THEN
		   MC_MoveAbsolute_0.eDirection     := 1;
		END_IF 
		IF (BasicControl.Para.Direction=3)THEN
		   MC_MoveAbsolute_0.eDirection     := 3;
		END_IF 
		MC_MoveAbsolute_0(stAxis:=vxAxis);
        (* check if commanded position is reached *)
        IF (MC_MoveAbsolute_0.bBusy = TRUE) THEN
            MC_MoveAbsolute_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_READY;
        END_IF
        (* check if error occured *)
        IF (MC_MoveAbsolute_0.bError = TRUE) THEN
            BasicStatus.Status.ErrorID := MC_MoveAbsolute_0.nErrorID;
            MC_MoveAbsolute_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF
		

	

(******************** START ADDITIVE MOVEMENT **********************)
    AxisStep_enum.STATE_MOVE_ADDITIVE:  (* STATE: Start additive movement *)
		MC_MoveAdditive_0.fDistance      := BasicControl.Para.Distance;
        MC_MoveAdditive_0.fVelocity      := BasicControl.Para.Velocity;
        MC_MoveAdditive_0.fAcceleration  := BasicControl.Para.Acceleration;
        MC_MoveAdditive_0.fDeceleration  := BasicControl.Para.Deceleration;
		MC_MoveAdditive_0.fJerk          := 1000000;
        MC_MoveAdditive_0.bExecute := TRUE;
        (* check if commanded distance is reached *)
        IF (MC_MoveAdditive_0.bDone = TRUE) THEN
            MC_MoveAdditive_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_READY;
        END_IF
        (* check if error occured *)
        IF (MC_MoveAdditive_0.bError = TRUE) THEN
            BasicStatus.Status.ErrorID := MC_MoveAdditive_0.nErrorID;
            MC_MoveAdditive_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF
		

(******************** START VELOCITY MOVEMENT **********************)
    AxisStep_enum.STATE_MOVE_VELOCITY:  (* STATE: Start velocity movement *)
		MC_MoveVelocity_0.fVelocity := BasicControl.Para.Velocity;
        MC_MoveVelocity_0.fAcceleration  := BasicControl.Para.Acceleration;
        MC_MoveVelocity_0.fDeceleration  := BasicControl.Para.Deceleration;
		MC_MoveVelocity_0.fJerk          := 1000000;
        MC_MoveVelocity_0.bExecute := TRUE;
        (* check if commanded velocity is reached *)
        IF (MC_MoveVelocity_0.bInVelocity = TRUE) THEN
            MC_MoveVelocity_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_READY;
        END_IF
        (* check if error occured *)
        IF (MC_MoveVelocity_0.bError = TRUE) THEN
            BasicStatus.Status.ErrorID := MC_MoveVelocity_0.nErrorID;
            MC_MoveVelocity_0.bExecute := FALSE;
            AxisStep := AxisStep_enum.STATE_ERROR;
        END_IF


(******************** FB-ERROR OCCURED *************************)
    AxisStep_enum.STATE_ERROR:  (* STATE: Error *)
        (* check if FB indicates an axis error *)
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
        Function Block Calls*)

(************************** MC_POWER ****************************)
MC_Power_0(stAxis:=vxAxis,bEnableNegative := TRUE,bEnablePositive :=TRUE);
(************************** MC_HOME *****************************)
MC_Home_0(stAxis:=vxAxis);
(********************** MC_MOVEABSOLUTE *************************)
MC_MoveAbsolute_0(stAxis:=vxAxis);
(********************** MC_MOVEADDITIVE *************************)
MC_MoveAdditive_0(stAxis:=vxAxis);
(********************** MC_MOVEVELOCITY *************************)
MC_MoveVelocity_0(stAxis:=vxAxis);
(************************** MC_STOP *****************************)
MC_Stop_0(stAxis:=vxAxis);
(************************** MC_Jog ****************************)
MC_Jog_0(stAxis:=vxAxis);

(************************** MC_RESET ****************************)
MC_Reset_0(stAxis:=vxAxis);
(************************** MC_AddGrp ****************************)



