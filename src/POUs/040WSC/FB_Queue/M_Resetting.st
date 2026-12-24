// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Queue/M_Resetting
// === DECLARATION ===
METHOD M_Resetting : BOOL

// === IMPLEMENTATION ===
CASE iResettingSequence OF
	
0:
	M_Resetting := FALSE;	
	tonPowerOn(IN:=FALSE,PT:=T#2S);
	IF  THIS^.stMoversReadyToLeave.List[0] > 0 	 		
		THEN  
		FOR i:= 1TO  THIS^.stMoversReadyToLeave.List[0]  DO
			iMoverTaken 									:= THIS^.stMoversReadyToLeave.List[i] ;
			IF iMoverTaken > 0   
			THEN 			 
				control.BasicControl[iMoverTaken].Command.Power := TRUE;	
			END_IF
		END_FOR
	END_IF 
	iResettingSequence									:= 10;
	//_Configuration:=P_Configuration;
	
10:
	tonPowerOn(IN:=TRUE,PT:=T#2S);
	IF tonPowerOn.Q THEN
		iResettingSequence								:= 20;
	END_IF
	
20:
	IF  THIS^.stMoversReadyToLeave.List[0] > 0 	 		
		THEN  
		FOR i:= 1TO  THIS^.stMoversReadyToLeave.List[0]  DO
			iMoverTaken 									:= THIS^.stMoversReadyToLeave.List[i] ;
			IF iMoverTaken > 0   
			THEN 			 
				control.BasicControl[iMoverTaken].Para.Acceleration		:= _Configuration.Acc;
				control.BasicControl[iMoverTaken].Para.Deceleration		:= _Configuration.Dec;
				control.BasicControl[iMoverTaken].Para.Direction 		:= 1;			 
				control.BasicControl[iMoverTaken].Para.Acceleration		:= _Configuration.Acc;
				control.BasicControl[iMoverTaken].Para.Deceleration		:= _Configuration.Dec;
				control.BasicControl[iMoverTaken].Para.Postion		    :=  _Configuration.Pos;
				IF control.BasicStatus[iMoverTaken].Status.MonitorStatus.5 THEN
					control.BasicControl[iMoverTaken].Para.Velocity		:= _Configuration.Velo_area;					
				ELSE
					control.BasicControl[iMoverTaken].Para.Velocity		:= _Configuration.Velo;					
				END_IF

				control.BasicControl[iMoverTaken].Para.Gap		:= _Configuration.Gap;
				
				IF control.BasicStatus[iMoverTaken].Status.ActPosition <  _Configuration.Pos-position_dead_zone 
					OR control.BasicStatus[iMoverTaken].Status.ActPosition >  _Configuration.Pos+position_dead_zone THEN
					
					control.BasicControl[iMoverTaken].Command.MoveAbsolute := TRUE;
					
				END_IF 		
			END_IF
		END_FOR
	END_IF 
	iResettingSequence									:= 30;
	
30:	
	M_Resetting := TRUE;	 
END_CASE
