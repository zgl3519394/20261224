// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Station/M_TStation
// === DECLARATION ===
METHOD M_TStation : INT
VAR_INPUT
END_VAR

// === IMPLEMENTATION ===
IF pLocationAhead1=0 THEN
	RETURN ;
END_IF 
CASE iProcessSequence OF 
	0: // Idle 	
		MEMSET(ADR(RET_FTS),0,SIZEOF(RET_FTS));
		j																:=0;
		ConfigurationAct												:= ConfigurationSet;
		//move the valid data to the actual configration
		MEMSET(ADR(ConfigurationAct.PositionsPara),0,SIZEOF(ConfigurationAct.PositionsPara));	
		IsSimulationMode := ConfigurationSet.IsSimulation;	
		FOR i:= 1 TO  10 DO
			IF ConfigurationSet.PositionsPara[i].valid THEN
				j														:= j+1;
				ConfigurationAct.PositionsPara[j].Data						:=ConfigurationSet.PositionsPara[i].Data;
				ConfigurationAct.PositionsPara[j].valid						:=ConfigurationSet.PositionsPara[i].Valid;				
			END_IF
		END_FOR		
		ConfigurationAct.NumPositions									:= j;	
		IF CMD_FTS.ControlCmd = EStationCMD.GET_MOVER THEN
			IF ConfigurationSet.StationMode									= eStationMode.T_MODE  THEN
				iProcessSequence											:= 10;	
				ConfigurationAct.StationMode								:=eStationMode.T_MODE;
			ELSIF ConfigurationSet.StationMode= eStationMode.BYPASS_MODE  THEN
				 ConfigurationAct.StationMode								:=eStationMode.BYPASS_MODE;
				 iProcessSequence											:=100;
			END_IF
		END_IF

	10:
		iNumMoverRequired											:= ConfigurationAct.NumPositions-_MoversInLocation.P_NumInList;
		iNumMoversAvailable											:= pLocationAhead1^.stMoversReadyToLeave.List[0];
		iNumMoverGetIntoProcess										:= MIN(iNumMoverRequired,iNumMoversAvailable);
		iNumMoverGetIntoProcessAct									:=iNumMoverGetIntoProcess;
		//IF IsSimulationMode THEN
		//	CMD_FTS.ControlCmd										:=EStationCMD.GET_MOVER;
		//END_IF
		IF CMD_FTS.ControlCmd = EStationCMD.GET_MOVER  AND   EnableGetMover THEN
			RET_FTS.CmdValue											:=0; // in process 1 when complete 
			RET_FTS.ControlCmd 											:= EStationCMD.GET_MOVER; //active command
			IF  _MoversInLocation.P_NumInList=ConfigurationAct.NumPositions THEN
				iProcessSequence										:= 30;				 
			ELSIF iNumMoverGetIntoProcess>=1  THEN
				FOR i:=1 TO iNumMoverGetIntoProcess DO							
					iMoverTaken											:=M_GetMover(); 
					IF iMoverTaken>0 THEN
						_MoversInLocation.M_AddToList(IDToAdd:=iMoverTaken); 
					ELSE
						EXIT;
					END_IF
				END_FOR	
				iProcessSequence										:= 20;		
			END_IF
		END_IF
		
	20:
		j																:= _MoversInLocation.P_NumInList-iNumMoverGetIntoProcessAct;
		IF j>=0 THEN 		 
			FOR i:= 1TO iNumMoverGetIntoProcessAct  DO		
					j															:=j+1;		 
					iMoverID                                                :=_MoversInLocation.List[j];
					control.BasicControl[iMoverID].Para.Acceleration		:= ConfigurationAct.Acc; 
					control.BasicControl[iMoverID].Para.Deceleration		:= ConfigurationAct.Dec; 
					control.BasicControl[iMoverID].Para.Gap					:= ConfigurationAct.Gap; 
					control.BasicControl[iMoverID].Para.Velocity 			:= ConfigurationAct.Velo;
					control.BasicControl[iMoverID].Para.Postion             := ConfigurationAct.PositionsPara[ ConfigurationAct.NumPositions+1-j].Data;
					control.BasicControl[iMoverID].Command.MoveAbsolute     := TRUE;
					RET_FTS.Number 										    := j;
					RET_FTS.Parameter[j].ID 	                            := _MoversInLocation.List[j];  				//acsend
					RET_FTS.Parameter[j].Value 							     := ConfigurationAct.PositionsPara[ ConfigurationAct.NumPositions+1-j].Data; //descend
					
			END_FOR
		ELSE
			iProcessSequence											:= 10;	
		END_IF
		IF _MoversInLocation.P_NumInList=ConfigurationAct.NumPositions THEN
			iProcessSequence											:= 30;	
		ELSE
			iProcessSequence											:= 10;	
		END_IF			

	30:
		IsAllMoversInPosition := TRUE; 	
		FOR I := 1 TO ConfigurationAct.NumPositions  DO 
			iMoverID := _MoversInLocation.List[i];
			IF control.BasicStatus[iMoverID].Status.ActPosition >  control.BasicControl[iMoverID].Para.Postion-position_dead_zone
			AND control.BasicStatus[iMoverID].Status.ActPosition <  control.BasicControl[iMoverID].Para.Postion +position_dead_zone 
			AND control.BasicStatus[iMoverID].Status.ActVelocity < 100000 THEN
			
				IsAllMoversInPosition := TRUE;
			ELSE
				IsAllMoversInPosition := FALSE;
			END_IF 	
		END_FOR
		IF IsAllMoversInPosition     THEN 
			RET_FTS.CmdValue 											:= EStationCMD.GET_MOVER; // in process 1 when complete 
			iProcessSequence 											:= 31; 
		END_IF

	31://disable power 
		IsAllMoversDisable := TRUE;
		FOR I := 1 TO ConfigurationAct.NumPositions  DO 
			iMoverID := _MoversInLocation.List[i];
			control.BasicControl[iMoverID].Command.Power := FALSE;
			IF control.BasicStatus[iMoverID].Status.AxisStep <> 0 THEN
				IsAllMoversInPosition := FALSE;
			ELSE
				IsAllMoversInPosition := TRUE;
			END_IF 	
		END_FOR		
		IF IsAllMoversDisable THEN
			iProcessSequence := 32;
		END_IF
		
	32://switch road
		IF IsSimulationMode THEN
			IsAllMoversEnable := TRUE;
			FOR I := 1 TO ConfigurationAct.NumPositions  DO 
				iMoverID := _MoversInLocation.List[i];
				control.BasicControl[iMoverID].Command.Power := TRUE;
				IF control.BasicStatus[iMoverID].Status.AxisStep = 10 THEN
					control.BasicControl[iMoverID].Command.Home := TRUE;
					control.BasicControl[iMoverID].Para.HomePosition := 240000;
					control.BasicControl[iMoverID].Para.SimuRoadID := ConfigurationAct.Switch_Road_id;
					IsAllMoversEnable := TRUE;
				ELSE
					IsAllMoversEnable := FALSE;
				END_IF 	
			END_FOR
			IF IsAllMoversEnable THEN
				iProcessSequence := 33;
			END_IF
		ELSE
			IsAllMoversSwitchDone := TRUE;
			FOR I := 1 TO ConfigurationAct.NumPositions  DO 
				iMoverID := _MoversInLocation.List[i];
				control.BasicControl[iMoverID].Command.SwitchRoad := TRUE;
				control.BasicControl[iMoverID].Para.SimuRoadID := ConfigurationAct.Switch_Road_id;
				IF control.BasicStatus[iMoverID].Status.RoadID = control.BasicControl[iMoverID].Para.SimuRoadID THEN
					IsAllMoversSwitchDone := TRUE;
				ELSE
					IsAllMoversSwitchDone := FALSE;
				END_IF 	
			END_FOR
			IF IsAllMoversSwitchDone THEN
				iProcessSequence := 33;
			END_IF
		END_IF
		
	33:
		IF IsSimulationMode THEN
			IsAllMoversSwitchDone := TRUE;
			FOR I := 1 TO ConfigurationAct.NumPositions  DO 
				iMoverID := _MoversInLocation.List[i];
				IF control.BasicStatus[iMoverID].Status.RoadID = control.BasicControl[iMoverID].Para.SimuRoadID  THEN

					IsAllMoversSwitchDone := TRUE;
				ELSE
					IsAllMoversSwitchDone := FALSE;
				END_IF 	
			END_FOR
			IF IsAllMoversSwitchDone THEN
				iProcessSequence := 34;
			END_IF
		ELSE
			IsAllMoversEnable := TRUE;
			FOR I := 1 TO ConfigurationAct.NumPositions  DO 
				iMoverID := _MoversInLocation.List[i];
				control.BasicControl[iMoverID].Command.Power := TRUE;
				IF control.BasicStatus[iMoverID].Status.AxisStep = 10 THEN
					IsAllMoversEnable := TRUE;
				ELSE
					IsAllMoversEnable := FALSE;
				END_IF 	
			END_FOR
			IF IsAllMoversEnable THEN
				iProcessSequence := 34;
			END_IF
		END_IF
		
	34: // remote station will now process the move 
		IF 	CMD_FTS.ControlCmd = EStationCMD.GIVE_MOVER THEN //station is ready to kick mover 
			RET_FTS.ControlCmd 											:=EStationCMD.GIVE_MOVER; // in process 2 when complete 			
			RET_FTS.CmdValue 											:=0; // in process 1 when complete 	
			FOR I:=1 TO ConfigurationAct.NumPositions DO	
				iMoverTaken												:=_MoversInLocation.M_RemoveFromList();
				rtrigInRange[iMoverTaken](CLK:=FALSE);
				ftrigInRange[iMoverTaken](CLK:=FALSE);
				stMoversReadyToLeave.M_AddToList(iMoverTaken);
			END_FOR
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
M_TStation := iProcessSequence;
