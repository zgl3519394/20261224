// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Station/M_Station_Velo
// === DECLARATION ===
METHOD M_Station_Velo : BOOL
VAR_INPUT
END_VAR

// === IMPLEMENTATION ===
	//While everything is operational if there is a mover available from the proceeeding station and there 
// is space in the queue, bring the next mover in send it to the queue location and mark it ready to leave
IF pLocationAhead1=0 THEN
	RETURN ;
END_IF 
CASE iProcessSequence OF 
	0: // Idle 	
		tonSimulation(IN:=FALSE);
		MEMSET(ADR(RET_FTS),0,SIZEOF(RET_FTS));
		j																:=0;
		ConfigurationAct											:= ConfigurationSet;
		//move the valid data to the actual configration
		MEMSET(ADR(ConfigurationAct.PositionsPara),0,SIZEOF(ConfigurationAct.PositionsPara));
		FOR i:= 1 TO  10 DO
			IF ConfigurationSet.PositionsPara[i].valid THEN
				j														:= j+1;
				ConfigurationAct.PositionsPara[j].Data					:=ConfigurationSet.PositionsPara[i].Data;
				ConfigurationAct.PositionsPara[j].valid					:=ConfigurationSet.PositionsPara[i].Valid;				
			END_IF
		END_FOR		
		ConfigurationAct.NumPositions								:= j;	
		IF ConfigurationSet.StationMode								= eStationMode.STATION_MODE_VELO  THEN
			iProcessSequence										:= 10;	
			ConfigurationAct.NumPositions							:= 1;	// only one mover  requested 
			 ConfigurationAct.StationMode							:=eStationMode.STATION_MODE_VELO;
		ELSIF ConfigurationSet.StationMode= eStationMode.BYPASS_MODE  THEN
			 ConfigurationAct.StationMode							:=eStationMode.BYPASS_MODE;
			 iProcessSequence											:=100;		 
		END_IF
		ConfigurationAct.PositionStart									:= ConfigurationAct.PositionsPara[j].Data-DistanceBefore;
		ConfigurationAct.PositionEnd									:= ConfigurationAct.PositionsPara[1].Data+DistanceAfter;		 

	10:
		// if require zero,  should go to wait CMD to kick off movers
		// get all the mover in one time in case of  woking in parall mode	
		//iNumMoverRequired											:= PAR_ConfigurationAct.NumPositions-_MoversInLocation.P_NumInList;
		iNumMoverRequired												:= 1;
		iNumMoversAvailable											:= pLocationAhead1^.stMoversReadyToLeave.List[0];
		iNumMoverGetIntoProcess										:= MIN(iNumMoverRequired,iNumMoversAvailable);
		IF IsSimulationMode THEN
			CMD_FTS.ControlCmd										:=EStationCMD.GET_MOVER;
		END_IF
		IF CMD_FTS.ControlCmd = EStationCMD.GET_MOVER AND   EnableGetMover  THEN
			RET_FTS.CmdValue											:=0; // in process 1 when complete 
			RET_FTS.ControlCmd 											:= EStationCMD.GET_MOVER; //active command
			IF   iNumMoversAvailable>=1  THEN			 
				iMoverTaken												:=M_GetMover(); 				 
				rtrigInProcess[iMoverTaken](CLK:=FALSE);
				rtrigInRange[iMoverTaken](CLK:=FALSE);
				ftrigInRange[iMoverTaken](CLK:=FALSE);
				_MoversInLocation.M_AddToList(IDToAdd:=iMoverTaken); 
				iProcessSequence										:= 20;		
			END_IF
		END_IF
		
	20:
		// move it to the processing positon - station _mode_Pos
		// move it to the end position and change the velo - station_mode_Velo
		iMoverID:=_MoversInLocation.List[1];
		control.BasicControl[iMoverID].Para.Acceleration 				:= ConfigurationAct.Acc; 
		control.BasicControl[iMoverID].Para.Deceleration				:= ConfigurationAct.Dec; 
		control.BasicControl[iMoverID].Para.Gap 						:= ConfigurationAct.Gap;   
		control.BasicControl[iMoverID].Para.Postion						:= ConfigurationAct.PositionEnd ;// move it to position end 
		IF control.BasicStatus[iMoverID].Status.ActPosition> ConfigurationAct.PositionStart THEN
			control.BasicControl[iMoverID].Para.Velocity				:= ConfigurationAct.Velo_Process;
		ELSE
 			control.BasicControl[iMoverID].Para.Velocity				:= ConfigurationAct.Velo;
		END_IF 
		RET_FTS.Number 												:=1;
		RET_FTS.Parameter[1].ID 											:=_MoversInLocation.List[1];  
		RET_FTS.Parameter[1].Value 										:=ConfigurationAct.PositionsPara[ 1].Data;	 
		control.BasicControl[iMoverID].Command.MoveAbsolute := TRUE; 
		iProcessSequence												:= 30;	
 		

	30:
	// move it to the target position
		iMoverID := _MoversInLocation.List[1];
		rtrigInProcess[1](CLK:= control.BasicStatus[iMoverID].Status.ActPosition> ConfigurationAct.PositionStart );
		IF rtrigInProcess[1].Q THEN
			control.BasicControl[iMoverID].Para.Velocity				:= ConfigurationAct.Velo_Process;
			control.BasicControl[iMoverID].Command.MoveAbsolute := TRUE; 
		END_IF 		
		//xAllMoversInPosition											:= MoverRef[_MoversInLocation.List[1]].Motion.MoveAbs_CA(TRUE);	
			IF control.BasicStatus[iMoverID].Status.ActPosition >  control.BasicControl[iMoverID].Para.Postion -position_dead_zone
			AND control.BasicStatus[iMoverID].Status.ActPosition <  control.BasicControl[iMoverID].Para.Postion +position_dead_zone 
			AND control.BasicStatus[iMoverID].Status.ActVelocity < 10000 THEN
			
			IsAllMoversInPosition := TRUE;
			ELSE
				IsAllMoversInPosition := FALSE;
			END_IF 	
		IF IsAllMoversInPosition     THEN 
			RET_FTS.CmdValue 											:=1; // in process 1 when complete 
			iProcessSequence 											:= 34; 
		END_IF				
		
	34: // remote station will now process the move 
		tonSimulation(IN:=TRUE,PT:=T#3S);
		tonTimeOut(IN:=TRUE,PT:=T#100MS );
		IF (IsSimulationMode AND tonSimulation.Q)
			OR tonTimeOut.Q 
			 THEN
			CMD_FTS.ControlCmd										:=EStationCMD.GIVE_MOVER;
		END_IF
		IF 	CMD_FTS.ControlCmd = EStationCMD.GIVE_MOVER THEN //station is ready to kick mover 
			RET_FTS.ControlCmd 											:=EStationCMD.GIVE_MOVER; // in process 2 when complete 			
			RET_FTS.CmdValue 											:=0; // in process 1 when complete 	
			iMoverTaken													:=_MoversInLocation.M_RemoveFromList();
			rtrigInRange[iMoverTaken](CLK:=FALSE);
			ftrigInRange[iMoverTaken](CLK:=FALSE);
			stMoversReadyToLeave.M_AddToList(iMoverTaken);			 
			iProcessSequence := 40; 
		END_IF
		
	40: // wait for movers to be taken 	
		IF stMoversReadyToLeave.P_NumInList < 1 THEN // no movers left ready to start again 
			iProcessSequence 											:= 50; 
			RET_FTS.CmdValue											:=1; // in process 1 when complete 			
			RET_FTS.Number 											:= 0;
		END_IF

	50:
		IF  CMD_FTS.ControlCmd = EStationCMD.GET_MOVER THEN
			iProcessSequence 											:= 0; 
		END_IF
		
	100:
		iMoverTaken														:=M_GetMover(); 
		IF iMoverTaken>0 THEN
			stMoversReadyToLeave.M_AddToList(iMoverTaken);
		END_IF
		iProcessSequence												:=0;		
END_CASE

