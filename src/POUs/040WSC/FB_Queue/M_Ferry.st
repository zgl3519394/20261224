// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Queue/M_Ferry
// === DECLARATION ===
METHOD M_Ferry : INT
VAR_INPUT
END_VAR

// === IMPLEMENTATION ===
CASE    iProcessSequence  OF	 
 0,10: 
 	IF stMoversReadyToLeave.List[0] < _Configuration.nNumMovers THEN
		iProcessSequence								:= 20;
	END_IF 	
	
 20:
 	 FOR i:=1 TO  LocationNumber DO
		IF  pLocationAhead[i]^.stMoversReadyToLeave.P_NumInList>0 THEN
			iProcessSequence							:= 30;	
			iLocationTaken								:= i;		
			EXIT;
		 END_IF
	 END_FOR
	 
30:
	IF _Configuration.StationMode  = eStationMode.BYPASS_MODE THEN
		iMoverTaken 									:= M_GetMover();
		iProcessSequence										:= 10;	 
		stMoversReadyToLeave.M_AddToList(iMoverTaken); 
	ELSE
		IF  pLocationAhead[iLocationTaken]^.stMoversReadyToLeave.List[0] > 0 
			AND stMoversReadyToLeave.List[0] < _Configuration.nNumMovers  AND EnableGetMover  THEN  
			iMoverTaken 									:=  pLocationAhead[iLocationTaken]^.M_GiveMover(); // get a mover from the next station 
			IF iMoverTaken > 0 THEN // bring it into the station and send it to a position
				_MoversInLocation.M_AddToList(iMoverTaken); 
				control.BasicControl[iMoverTaken].Para.Acceleration		:= _Configuration.Acc; 
				control.BasicControl[iMoverTaken].Para.Deceleration		:= _Configuration.Dec; 
				control.BasicControl[iMoverTaken].Para.Gap					:= _Configuration.Gap; 
				control.BasicControl[iMoverTaken].Para.Velocity 			:= _Configuration.Velo;
				control.BasicControl[iMoverTaken].Para.RoadID1             := UDINT_TO_UINT(control.BasicStatus[iMoverTaken].Status.RoadID);
				CASE _Configuration.ForkDir OF
					11:
						control.BasicControl[iMoverTaken].Para.RoadID2             := _Configuration.Road_id;
						control.BasicControl[iMoverTaken].Para.RoadEndPos1         := 0;
						control.BasicControl[iMoverTaken].Para.RoadStartPos2		:= 0;
					12:
						control.BasicControl[iMoverTaken].Para.RoadID2             := _Configuration.Road_id;
						control.BasicControl[iMoverTaken].Para.RoadEndPos1         := 0;
						control.BasicControl[iMoverTaken].Para.RoadStartPos2		:= _Configuration.Road_Length;
						
					21:
						control.BasicControl[iMoverTaken].Para.RoadID2             := _Configuration.Road_id;
						control.BasicControl[iMoverTaken].Para.RoadEndPos1         := _Configuration.Get_Road_Length[1];
						control.BasicControl[iMoverTaken].Para.RoadStartPos2		:= 0;
						
					22:
						control.BasicControl[iMoverTaken].Para.RoadID2             := _Configuration.Road_id;
						control.BasicControl[iMoverTaken].Para.RoadEndPos1         := _Configuration.Get_Road_Length[1];
						control.BasicControl[iMoverTaken].Para.RoadStartPos2		:= _Configuration.Road_Length;
				END_CASE
				control.BasicControl[iMoverTaken].Para.RoadEndPos2         := _Configuration.Pos;
				control.BasicControl[iMoverTaken].Command.MoveAbsoluteFork := TRUE;
			END_IF	
		END_IF
		iProcessSequence										:= 40;	 
	END_IF
	
	40:
		iMoverID := _MoversInLocation.M_GetFirstInList();
		//iMoverID :=iMoverTaken;
		IF _Configuration.ForkDir = 11 OR _Configuration.ForkDir= 21 THEN
			IF control.BasicStatus[iMoverID].Status.ActPosition >  300000
			AND control.BasicStatus[iMoverID].Status.RoadID = _Configuration.Road_ID THEN
				iMoverTaken := _MoversInLocation.M_RemoveFromList();
				stMoversReadyToLeave.M_AddToList(iMoverTaken);  
				iProcessSequence										:= 50;   //lsr
			END_IF
				
		ELSIF _Configuration.ForkDir = 12 OR _Configuration.ForkDir = 22  THEN
			
			IF control.BasicStatus[iMoverID].Status.ActPosition <  (_Configuration.Road_Length - 300000)
			AND control.BasicStatus[iMoverID].Status.RoadID = _Configuration.Road_ID THEN
				iMoverTaken := _MoversInLocation.M_RemoveFromList();
				stMoversReadyToLeave.M_AddToList(iMoverTaken); 	 
				iProcessSequence										:= 50;   //lsr
			END_IF
		END_IF
		
	 50:
		iProcessSequence										:= 10;	
		
 END_CASE
