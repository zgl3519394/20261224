// PATH: _root/Device/Plc Logic/Application/POUs/020Interface/MotorItf
// === DECLARATION ===
PROGRAM MotorItf
VAR
	AxisAction : FB_AxisAction;
	MoverMonitor : MoverMonitorInfo;
	FTSAxisGetPos : ARRAY[1..Config.MAX_MOVER] OF FTS_NCGenerator;
	i:UINT;
	target_road_id : UINT;
	target_mover_id : UINT;
	init_flag : BOOL;
	bSwitchRoad : BOOL;
	iStatus : INT;
END_VAR

// === IMPLEMENTATION ===
IF SIZEOF(GVL_FTS_Status.Outputs) = 22 THEN
    Control.ActiveMoverCount := MIN(GVL_FTS_Status.Outputs.actived_mover_count, Config.MAX_MOVER);
END_IF;

IF NOT(init_flag) THEN
	target_road_id := 1;
	init_flag := TRUE;
END_IF

IF bSwitchRoad THEN
	iStatus := AxisAction.SwitchMoverRoad(target_mover_id,target_road_id);
	IF iStatus = 1 THEN
		bSwitchRoad := FALSE;
	END_IF
ELSE
	iStatus := 0;
	FOR i:=1 TO Control.ActiveMoverCount BY 1 DO
		IF Control.BasicControl[i].Command.SwitchRoad AND Control.BasicControl[i].Para.SimuRoadID <> 0 THEN
			bSwitchRoad := TRUE;
			Control.BasicControl[i].Command.SwitchRoad := FALSE;
			target_mover_id := i;
			target_road_id := Control.BasicControl[i].Para.SimuRoadID;
			EXIT;
		END_IF
	END_FOR
END_IF

IF NOT control.SimulationMode THEN
	FOR i:=1 TO Control.ActiveMoverCount BY 1 DO
		FTSAxisGetPos[i](stAxis := Control.vxFTSRef[i],fCycleTime :=0.004,nWindowSize := 0);
		IF AxisAction.GetAxisStatus(i, ADR(MoverMonitor)) = 0 THEN

		
		Control.BasicStatus[i].Status.ActVelocity := MoverMonitor.velocity;
		Control.BasicStatus[i].Status.RoadID := MoverMonitor.road_id;
		control.vxFTSRef[i].stCodToNCParam.fActualPos := MoverMonitor.road_position;
		Control.BasicStatus[i].Status.ActPosition := MoverMonitor.road_position;
		
		control.vxFTSRef[i].stCodToNCParam.nRoadID := MoverMonitor.road_id;
		control.vxFTSRef[i].stCodToNCParam.fActualVel := MoverMonitor.velocity;
		control.vxFTSRef[i].stCodToNCParam.fActualTorque := MoverMonitor.current;
		IF MoverMonitor.state = 99 THEN
			Control.BasicControl[i].Command.Power := FALSE;
		END_IF
		
		IF MoverMonitor.ex_status = 65535 THEN
			Control.BasicStatus[i].Status.MonitorStatus.1 := TRUE;
		ELSE
			Control.BasicStatus[i].Status.MonitorStatus.1 := FALSE;
		END_IF
		END_IF;
		(****************************************************)
		
		(*IF Control.BasicStatus[i].Status.AxisStep >= AxisStep_enum.STATE_READY AND Control.BasicStatus[i].Status.AxisStep< AxisStep_enum.STATE_TORQUE_MODE THEN
			AxisAction.SetAxisCmd(i,0,LREAL_TO_DINT(Control.vxFTSRef[i].stNcTOPLC.fModuloSetPos),LREAL_TO_DINT(Control.vxFTSRef[i].stNcTOPLC.fSetVelo),Control.vxFTSRef[i].stNcTOPLC.nCuRoadID);
		ELSIF  Control.BasicStatus[i].Status.AxisStep = AxisStep_enum.STATE_TORQUE_MODE THEN
			AxisAction.SetAxisCmd(i,LREAL_TO_INT(Control.vxFTSRef[i].stNcTOPLC.fSetTorque),LREAL_TO_DINT(Control.BasicStatus[i].Status.ActPosition),LREAL_TO_DINT(Control.vxFTSRef[i].stNcTOPLC.fSetVelo),Control.vxFTSRef[i].stNcTOPLC.nCuRoadID);	
		END_IF
		
		IF Control.BasicControl[i].Command.SwitchTorqueMode THEN
			AxisAction.SwitchControlMode(i,3);
		ELSE
			AxisAction.SwitchControlMode(i,1);
		END_IF
		AxisAction.AxisPower(i,Control.BasicControl[i].Command.Power);*)
		
		IF Control.BasicStatus[i].Status.AxisStep >= AxisStep_enum.STATE_READY AND Control.BasicStatus[i].Status.AxisStep< AxisStep_enum.STATE_TORQUE_MODE THEN
                        AxisAction.AxisPower(i,Control.BasicControl[i].Command.Power);
                        AxisAction.SetAxisCmd(i,0,LREAL_TO_DINT(Control.vxFTSRef[i].stNcTOPLC.fModuloSetPos),LREAL_TO_DINT(Control.vxFTSRef[i].stNcTOPLC.fSetVelo),Control.vxFTSRef[i].stNcTOPLC.nCuRoadID);
        ELSIF  Control.BasicStatus[i].Status.AxisStep = AxisStep_enum.STATE_TORQUE_MODE THEN
                        AxisAction.AxisPower(i,Control.BasicControl[i].Command.Power);
                        AxisAction.SetAxisCmd(i,LREAL_TO_INT(Control.vxFTSRef[i].stNcTOPLC.fSetTorque),LREAL_TO_DINT(Control.BasicStatus[i].Status.ActPosition),LREAL_TO_DINT(Control.vxFTSRef[i].stNcTOPLC.fSetVelo),Control.vxFTSRef[i].stNcTOPLC.nCuRoadID);        
        END_IF
                
         IF Control.BasicControl[i].Command.SwitchTorqueMode THEN
                        AxisAction.SwitchControlMode(i,3);
         ELSE
                        AxisAction.SwitchControlMode(i,1);
         END_IF
         IF NOT Control.BasicControl[i].Command.Power THEN
                        AxisAction.AxisPower(i,FALSE);
         END_IF
	END_FOR

ELSE
	FOR i:=1 TO Control.SimulationMoverCount BY 1 DO
		FTSAxisGetPos[i](stAxis := Control.vxFTSRef[i],fCycleTime :=0.001);
		control.vxFTSRef[i].stCodToNCParam.fActualPos := Control.BasicStatus[i].Status.ActPosition;
		control.vxFTSRef[i].stCodToNCParam.nRoadID := UDINT_TO_UINT(Control.BasicStatus[i].Status.RoadID);
	END_FOR
END_IF 
