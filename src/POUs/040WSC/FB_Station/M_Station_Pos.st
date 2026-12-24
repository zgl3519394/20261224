// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Station/M_Station_Pos
// === DECLARATION ===
METHOD M_Station_Pos : INT
VAR_INPUT
END_VAR

// === IMPLEMENTATION ===
//  multimover  , one position 
IF pLocationAhead1=0 THEN
	RETURN ;
END_IF 
CASE iProcessSequence OF 
	0: // Idle 	
		tonSimulation(IN:=FALSE);
		MEMSET(ADR(RET_FTS),0,SIZEOF(RET_FTS));
		j																:=0;
		ConfigurationAct													:= ConfigurationSet;
		//move the valid data to the actual configration
		MEMSET(ADR(ConfigurationAct.PositionsPara),0,SIZEOF(ConfigurationAct.PositionsPara));		
		FOR i:= 1 TO  10 DO
			IF ConfigurationSet.PositionsPara[i].valid THEN
				j														:= j+1;
				ConfigurationAct.PositionsPara[j].Data						:=ConfigurationSet.PositionsPara[i].Data;
				ConfigurationAct.PositionsPara[j].valid						:=ConfigurationSet.PositionsPara[i].Valid;				
			END_IF
		END_FOR		
		ConfigurationAct.NumPositions									:= j;	
		IF CMD_FTS.ControlCmd = EStationCMD.GET_MOVER THEN
			IF ConfigurationSet.StationMode									= eStationMode.STATION_MODE_POS  THEN
				iProcessSequence											:= 10;	
				 ConfigurationAct.StationMode								:=eStationMode.STATION_MODE_POS;
			ELSIF ConfigurationSet.StationMode= eStationMode.BYPASS_MODE  THEN
				 ConfigurationAct.StationMode								:=eStationMode.BYPASS_MODE;
				 iProcessSequence											:=100;
			END_IF
		END_IF

	10:
		// if require zero,  should go to wait CMD to kick off movers
		// get all the mover in one time in case of  woking in parall mode	
		iNumMoverRequired												:= ConfigurationAct.NumPositions-_MoversInLocation.P_NumInList;
		iNumMoversAvailable											:= pLocationAhead1^.stMoversReadyToLeave.List[0];
		iNumMoverGetIntoProcess										:= MIN(iNumMoverRequired,iNumMoversAvailable);
		iNumMoverGetIntoProcessAct									:=iNumMoverGetIntoProcess;
		IF IsSimulationMode THEN
			CMD_FTS.ControlCmd										:=EStationCMD.GET_MOVER;
		END_IF
		IF CMD_FTS.ControlCmd = EStationCMD.GET_MOVER  AND   EnableGetMover THEN
			RET_FTS.CmdValue											:=0; // in process 1 when complete 
			RET_FTS.ControlCmd 											:= EStationCMD.GET_MOVER; //active command
			IF  _MoversInLocation.P_NumInList=ConfigurationAct.NumPositions THEN
				iProcessSequence										:= 30;				 
			ELSIF iNumMoverGetIntoProcess>=1  THEN
				FOR i:=1 TO iNumMoverGetIntoProcess DO							
					iMoverTaken											:= pLocationAhead1^.stMoversReadyToLeave.List[1]; 
					IF iMoverTaken>0 AND Control.vxFTSRef[iMoverTaken].stNcTOPLC.nCuRoadID = ConfigurationAct.Road_ID THEN
						iMoverTaken										:=M_GetMover(); 
						rtrigInRange[iMoverTaken](CLK:=FALSE);
						ftrigInRange[iMoverTaken](CLK:=FALSE);
						IF  StationList[iMoverTaken].CheckIfEnable(ID) THEN							
							_MoversInLocation.M_AddToList(IDToAdd:=iMoverTaken); 	
						ELSIF NOT StationList[iMoverTaken].CheckIfEnable(ID)  AND _MoversInLocation.List[0]=0 THEN
							// if  is not enable in this station ,move it to ready list
							stMoversReadyToLeave.M_AddToList(iMoverTaken);	
							iNumMoverGetIntoProcessAct						:= iNumMoverGetIntoProcessAct-1;
						ELSE	
							_MoversInLocation.M_AddToList(IDToAdd:=iMoverTaken); 								
						END_IF
					ELSE
						EXIT;
					END_IF
				END_FOR	
				iProcessSequence										:= 20;		
			END_IF
		END_IF
		
	20:
		// move it to the processing positon - station _mode_Pos
		// move it to the end position and change the velo - station_mode_Velo
		j																:= _MoversInLocation.P_NumInList-iNumMoverGetIntoProcessAct;
		//if one is put into readylist, j<0, what to do?
		IF j>=0 THEN 		 
			FOR i:= 1TO iNumMoverGetIntoProcessAct  DO		
					j															:=j+1;		 
					iMoverID                                                :=_MoversInLocation.List[j];
					control.BasicControl[iMoverID].Para.Acceleration		:= ConfigurationAct.Acc; 
					control.BasicControl[iMoverID].Para.Deceleration		:= ConfigurationAct.Dec; 
					control.BasicControl[iMoverID].Para.Gap					:= ConfigurationAct.Gap; 
					control.BasicControl[iMoverID].Para.Velocity 			:= ConfigurationAct.Velo;
					control.BasicControl[iMoverID].Para.Postion					:=ConfigurationAct.PositionsPara[ ConfigurationAct.NumPositions+1-j].Data+
																					Compensition[iMoverID];
					control.BasicControl[iMoverID].Para.Direction := 1;
					control.BasicControl[iMoverID].Command.MoveAbsolute := TRUE;
					RET_FTS.Number 										:= j;
					RET_FTS.Parameter[ConfigurationAct.NumPositions+1-j].ID 	:=_MoversInLocation.List[j];  				//acsend
					RET_FTS.Parameter[j].Value 									:=ConfigurationAct.PositionsPara[ j].Data; //descend
					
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
	// move it to the target position
		// Confirm only a full station with every mover in tolerance.
        IsAllMoversInPosition := FALSE;
        IF (ConfigurationAct.NumPositions >= 1) AND (ConfigurationAct.NumPositions <= 10)
            AND (_MoversInLocation.P_NumInList = ConfigurationAct.NumPositions) THEN
            IsAllMoversInPosition := TRUE;
            FOR i := 1 TO ConfigurationAct.NumPositions DO
                iMoverID := _MoversInLocation.List[i];
                IF (iMoverID < 1) OR (iMoverID > config.MAX_MOVER) THEN
                    IsAllMoversInPosition := FALSE;
                    EXIT;
                END_IF
                IF NOT ((Control.BasicStatus[iMoverID].Status.ActPosition > Control.BasicControl[iMoverID].Para.Postion - position_dead_zone)
                    AND (Control.BasicStatus[iMoverID].Status.ActPosition < Control.BasicControl[iMoverID].Para.Postion + position_dead_zone)
                    AND (ABS(Control.BasicStatus[iMoverID].Status.ActVelocity) < 10000)) THEN
                    IsAllMoversInPosition := FALSE;
                    EXIT;
                END_IF
            END_FOR
        END_IF
        IF IsAllMoversInPosition     THEN 
			RET_FTS.CmdValue 											:=EStationCMD.GET_MOVER; // in process 1 when complete 
			iProcessSequence 											:= 34;
			RET_FTS.ControlCmd := EStationCMD.GET_MOVER; 
		END_IF		
	
		
	34: // remote station will now process the move 
		tonSimulation(IN:=TRUE,PT:=T#3S);
		IF IsSimulationMode AND tonSimulation.Q THEN
			CMD_FTS.ControlCmd										:=EStationCMD.GIVE_MOVER;
		END_IF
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
M_Station_Pos := iProcessSequence;

