// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Queue/M_GateWay
// === DECLARATION ===
METHOD M_GateWay : INT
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
			END_IF	
		END_IF
		iProcessSequence										:= 40;	 
	END_IF
	
	40:
		iMoverID := _MoversInLocation.M_GetFirstInList();
		IF  control.BasicStatus[iMoverID].Status.RoadID = _Configuration.Road_ID AND NOT control.BasicStatus[iMoverID].Status.MonitorStatus.2 THEN
			IF ABS(control.BasicStatus[iMoverID].Status.ActVelocity)<10000 THEN 
				control.BasicControl[iMoverID].Command.Power := TRUE;
			    iProcessSequence										:= 50;
			END_IF
			//control.BasicControl[iMoverID].Command.Power := TRUE;
			//iProcessSequence										:= 50;
		END_IF
			
		
	50:
		iMoverID := _MoversInLocation.M_GetFirstInList();
		IF  control.BasicStatus[iMoverID].Status.AxisStep =  10 THEN
			iMoverTaken := _MoversInLocation.M_RemoveFromList();
			stMoversReadyToLeave.M_AddToList(iMoverTaken);
			iProcessSequence										:= 10;	
		END_IF
		
 END_CASE
