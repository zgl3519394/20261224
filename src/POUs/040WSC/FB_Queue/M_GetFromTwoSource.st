// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Queue/M_GetFromTwoSource
// === DECLARATION ===
METHOD M_GetFromTwoSource  : BOOL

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
	 iLocationTaken					:=0;
 	 FOR i:=1 TO  LocationNumber DO
		 MoverIDTaken[i]				:= pLocationAhead[i]^.M_ReadFirstMover();
		 IF  MoverIDTaken[i]>iLocationTaken THEN
			 iLocationTaken			:=i;
			 iMoverTaken			:=MoverIDTaken[i];
		 END_IF
	 END_FOR
 
30:// tempory use
	  IF 	iMoverTaken = config.MAX_MOVER THEN
		IF  iLocationTaken=1 THEN
			iLocationTaken		:=2;
		ELSE
			iLocationTaken		:=1;
		END_IF	
	  END_IF
	iProcessSequence								:= 40;	  
	
40:
	IF _Configuration.StationMode  = eStationMode.BYPASS_MODE THEN
		iMoverTaken 									:= M_GetMover();
		stMoversReadyToLeave.M_AddToList(iMoverTaken); 
	ELSE
		IF pLocationAhead[iLocationTaken]^._MoversInLocation.List[0]=0 THEN  
			iMoverTaken 									:=  pLocationAhead[iLocationTaken]^.M_GetMover(); // get a mover from the next station 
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
	iProcessSequence										:= 10;	  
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
