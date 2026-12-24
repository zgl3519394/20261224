// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Queue/M_GetFromOneSource
// === DECLARATION ===
METHOD M_GetFromOneSource : BOOL
VAR_INPUT
END_VAR

// === IMPLEMENTATION ===
IF pLocationAhead1=0 THEN
	RETURN ;
END_IF


IF  pLocationAhead1^.stMoversReadyToLeave.List[0] > 0 
	AND stMoversReadyToLeave.List[0] < _Configuration.nNumMovers  
	THEN  
	
	IF _Configuration.StationMode  = eStationMode.BYPASS_MODE THEN
		iMoverTaken 									:= M_GetMover();
		stMoversReadyToLeave.M_AddToList(iMoverTaken); 
	ELSE	
		iMoverTaken 									:= M_GetMover(); // get a mover from the next station 
		IF iMoverTaken > 0 THEN // bring it into the station and send it to a position 
			stMoversReadyToLeave.M_AddToList(iMoverTaken); 
			rtrigInRange[iMoverTaken](CLK:=FALSE);
			ftrigInRange[iMoverTaken](CLK:=FALSE); 			 
			control.BasicControl[iMoverTaken].Para.Acceleration			:= _Configuration.Acc;
			control.BasicControl[iMoverTaken].Para.Deceleration			:= _Configuration.Dec;
			control.BasicControl[iMoverTaken].Para.Direction := 1;	
				 
			control.BasicControl[iMoverTaken].Para.Acceleration		:= _Configuration.Acc;
			control.BasicControl[iMoverTaken].Para.Deceleration		:= _Configuration.Dec;
			control.BasicControl[iMoverTaken].Para.Postion		    :=  _Configuration.Pos;
			IF control.BasicStatus[iMoverTaken].Status.MonitorStatus.5 THEN
				control.BasicControl[iMoverTaken].Para.Velocity		:= _Configuration.Velo_area;					
			ELSE
				control.BasicControl[iMoverTaken].Para.Velocity		:= _Configuration.Velo;					
			END_IF

			control.BasicControl[iMoverTaken].Para.Gap		:= _Configuration.Gap;
			
			IF control.BasicStatus[iMoverTaken].Status.ActPosition >  _Configuration.Pos-position_dead_zone 
				AND control.BasicStatus[iMoverTaken].Status.ActPosition <  _Configuration.Pos+position_dead_zone THEN
				control.BasicControl[iMoverTaken].Command.MoveAbsolute := TRUE;
			END_IF 		
		END_IF 
	END_IF
 END_IF
 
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
	
// check the second branch
 IF pLocationAhead2 = 0 THEN
	RETURN ;
 END_IF
 
 
IF  pLocationAhead2^.stMoversReadyToLeave.List[0] > 0 
	AND stMoversReadyToLeave.List[0] < _Configuration.nNumMovers  
	THEN  
	 pLocationAhead1									:= pLocationAhead2;// all the methods are based on pLocation1, so take care
	IF _Configuration.StationMode  = eStationMode.BYPASS_MODE THEN
		iMoverTaken 									:= M_GetMover();
		stMoversReadyToLeave.M_AddToList(iMoverTaken); 
	ELSE	
		IF pLocationAhead1^._MoversInLocation.List[0]=0 THEN  
			iMoverTaken 									:= M_GetMover(); // get a mover from the next station 
			IF iMoverTaken > 0 THEN // bring it into the station and send it to a position 
				stMoversReadyToLeave.M_AddToList(iMoverTaken); 
				rtrigInRange[iMoverTaken](CLK:=FALSE);
				ftrigInRange[iMoverTaken](CLK:=FALSE); 			 
				control.BasicControl[iMoverTaken].Para.Acceleration			:= _Configuration.Acc;
				control.BasicControl[iMoverTaken].Para.Deceleration			:= _Configuration.Dec;
				control.BasicControl[iMoverTaken].Para.Direction := 1;		 
				control.BasicControl[iMoverTaken].Para.Acceleration		:= _Configuration.Acc;
				control.BasicControl[iMoverTaken].Para.Deceleration		:= _Configuration.Dec;
				control.BasicControl[iMoverTaken].Para.Postion		    :=  _Configuration.Pos;
				IF control.BasicStatus[iMoverTaken].Status.MonitorStatus.5 THEN
					control.BasicControl[iMoverTaken].Para.Velocity		:= _Configuration.Velo_area;					
				ELSE
					control.BasicControl[iMoverTaken].Para.Velocity		:= _Configuration.Velo;					
				END_IF

				control.BasicControl[iMoverTaken].Para.Gap		:= _Configuration.Gap;
				
				IF control.BasicStatus[iMoverTaken].Status.ActPosition >  _Configuration.Pos-position_dead_zone 
					AND control.BasicStatus[iMoverTaken].Status.ActPosition <  _Configuration.Pos+position_dead_zone THEN
					control.BasicControl[iMoverTaken].Command.MoveAbsolute := TRUE;
				END_IF 			
			END_IF 
		END_IF
	END_IF
 END_IF

