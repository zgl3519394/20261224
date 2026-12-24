// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Queue/M_Merge
// === DECLARATION ===
METHOD M_Merge : INT
VAR_INPUT
END_VAR

// === IMPLEMENTATION ===
 pLocationAhead[1]										:= pLocationAhead1;
 pLocationAhead[2]										:= pLocationAhead2; 
 LocationNumber											:=0;
 FOR i:=1 TO 2 DO	 
	 IF pLocationAhead[i] <>0 THEN
		 LocationNumber									:= LocationNumber+1;		
	 END_IF	  
 END_FOR

 IF LocationNumber=0 THEN
	 RETURN;
 END_IF
 
 CASE    iProcessSequence  OF	 
 0,10: 
 	IF stMoversReadyToLeave.List[0] < _Configuration.nNumMovers THEN
		iProcessSequence								:= 20;
	END_IF 	
 20:
 	IF iLocationTaken>0 AND iLocationTaken <= LocationNumber THEN
		IF  pLocationAhead[iLocationTaken]^.stMoversReadyToLeave.P_NumInList>0 THEN
			iProcessSequence							:= 30;			
	 	END_IF
	END_IF	  
	
30:
	IF _Configuration.StationMode  = eStationMode.BYPASS_MODE THEN
		iMoverTaken 									:= M_GetMover();
		stMoversReadyToLeave.M_AddToList(iMoverTaken); 
	ELSE
		IF  pLocationAhead[iLocationTaken]^.stMoversReadyToLeave.List[0] > 0 
			AND stMoversReadyToLeave.List[0] < _Configuration.nNumMovers  AND EnableGetMover  THEN  
			iMoverTaken :=  pLocationAhead[iLocationTaken]^.M_GiveMover(); // get a mover from the next station 
			IF iMoverTaken > 0  THEN // bring it into the station and send it to a position 
				_MoversInLocation.M_AddToList(iMoverTaken); 
				control.BasicControl[iMoverTaken].Para.Direction := 1;	 
				control.BasicControl[iMoverTaken].Para.Acceleration		:= _Configuration.Acc;
				control.BasicControl[iMoverTaken].Para.Deceleration		:= _Configuration.Dec;
				control.BasicControl[iMoverTaken].Para.RoadID1          := _Configuration.Get_Road_ID[iLocationTaken];
				control.BasicControl[iMoverTaken].Para.RoadID2          := _Configuration.Road_ID;
				control.BasicControl[iMoverTaken].Para.RoadEndPos1      := _Configuration.Get_Road_Length[iLocationTaken];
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
	iProcessSequence										:= 40;
40:
	IF 	_MoversInLocation.P_NumInList > 0 THEN
		FOR I := 1 TO _MoversInLocation.P_NumInList  DO 
			iMoverID := _MoversInLocation.List[i];
			IF control.BasicStatus[iMoverID].Status.RoadID = _Configuration.Road_id 
				AND Control.vxFTSRef[iMoverTaken].stNcTOPLC.nCuRoadID = _Configuration.Road_id THEN
				iMoverTaken := _MoversInLocation.M_RemoveFromList();
				stMoversReadyToLeave.M_AddToList(iMoverTaken); 
			END_IF
		END_FOR	  
	ELSE
		iProcessSequence   := 10;
	END_IF 
 END_CASE

  
// check if the mover is in the curve segments or not 
IF  stMoversReadyToLeave.List[0]>0 THEN
  	FOR i:= 1 TO stMoversReadyToLeave.List[0] DO
		j											:=stMoversReadyToLeave.List[i];		 		 
		rtrigInRange[j](CLK:= control.BasicStatus[iMoverTaken].Status.MonitorStatus.5);
		ftrigInRange[j](CLK:= control.BasicStatus[iMoverTaken].Status.MonitorStatus.5); 
		IF  rtrigInRange[j].Q THEN
			control.BasicControl[iMoverTaken].Para.Velocity					:= _Configuration.Velo_area;
			control.BasicControl[iMoverTaken].Command.MoveAbsolute := TRUE;
		ELSIF  ftrigInRange[j].Q THEN
			control.BasicControl[iMoverTaken].Para.Velocity					:= _Configuration.Velo;
			control.BasicControl[iMoverTaken].Command.MoveAbsolute := TRUE;		
		END_IF	
	END_FOR
END_IF
