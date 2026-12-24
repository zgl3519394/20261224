// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Queue/M_Diverge
// === DECLARATION ===
METHOD M_Diverge : INT
VAR_INPUT
END_VAR

// === IMPLEMENTATION ===
CASE    iProcessSequence  OF	 
 0,10: 
 	IF stMoversReadyToLeave.List[0] < _Configuration.nNumMovers THEN//当前动子个数小于匀速进入的个数,buffer区默认为最大动子数
		iProcessSequence								:= 20;
	END_IF 	
 20:
 	 FOR i:=1 TO  LocationNumber DO
		IF  pLocationAhead[i]^.stMoversReadyToLeave.P_NumInList>0 THEN
			 iProcessSequence							:= 30;	
			 iLocationTaken := i;	
			EXIT;
		 END_IF
	 END_FOR
	 
30:
	IF _Configuration.StationMode  = eStationMode.BYPASS_MODE THEN
		iMoverTaken 									:= M_GetMover();
		stMoversReadyToLeave.M_AddToList(iMoverTaken); 
	ELSE
		IF  pLocationAhead[iLocationTaken]^.stMoversReadyToLeave.List[0] > 0 
			AND stMoversReadyToLeave.List[0] < _Configuration.nNumMovers  AND EnableGetMover  THEN  
			iMoverTaken 									:=  pLocationAhead[iLocationTaken]^.M_GiveMover(); // get a mover from the next station 
			IF iMoverTaken > 0 THEN // bring it into the station and send it to a position 
				_MoversInLocation.M_AddToList(iMoverTaken); 
				rtrigInRange[iMoverTaken](CLK:=FALSE);
				ftrigInRange[iMoverTaken](CLK:=FALSE); 
				control.BasicControl[iMoverTaken].Para.Direction := 1;	 
				control.BasicControl[iMoverTaken].Para.Acceleration		:= _Configuration.Acc;
				control.BasicControl[iMoverTaken].Para.Deceleration		:= _Configuration.Dec;
				control.BasicControl[iMoverTaken].Para.RoadID1          := _Configuration.Get_Road_ID[1];
				control.BasicControl[iMoverTaken].Para.RoadID2          := _Configuration.Road_ID;
				control.BasicControl[iMoverTaken].Para.RoadEndPos1      := _Configuration.Get_Road_Length[1];
				control.BasicControl[iMoverTaken].Para.RoadStartPos2    := 0;
				control.BasicControl[iMoverTaken].Para.RoadEndPos2		:=  _Configuration.Pos;
				IF control.BasicStatus[iMoverTaken].Status.MonitorStatus.5 THEN
					control.BasicControl[iMoverTaken].Para.Velocity		:= _Configuration.Velo_area;					
				ELSE
					control.BasicControl[iMoverTaken].Para.Velocity		:= _Configuration.Velo;					
				END_IF

				control.BasicControl[iMoverTaken].Para.Gap		:= _Configuration.Gap;
				control.BasicControl[iMoverTaken].Command.MoveAbsoluteFork := TRUE;
				
			END_IF
		END_IF 
	END_IF
	iProcessSequence   := 40;
	
40:
	IF 	_MoversInLocation.P_NumInList > 0 THEN
		FOR I := 1 TO _MoversInLocation.P_NumInList  DO 
			iMoverID := _MoversInLocation.List[i];
			IF control.BasicStatus[iMoverID].Status.RoadID = _Configuration.Road_id THEN
				iMoverTaken := _MoversInLocation.M_RemoveFromList();
				stMoversReadyToLeave.M_AddToList(iMoverTaken); 
			END_IF
		END_FOR	  
	ELSE
		iProcessSequence   := 10;
	END_IF 	  
 END_CASE

