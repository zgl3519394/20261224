// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Queue/M_Halt
// === DECLARATION ===
METHOD M_Halt : BOOL

// === IMPLEMENTATION ===
CASE iHaltSequence OF
	0:
	M_Halt := FALSE;
	tonResetStopCmd(IN:=FALSE);
	IF THIS^.stMoversReadyToLeave.List[0] > 0 	THEN   
		j																		:=THIS^.stMoversReadyToLeave.List[0];
		IF j>0 THEN 	 
			FOR i:= 1TO j  DO
					iMoverID :=  stMoversReadyToLeave.List[i];		
					IF	iMoverID > 0 THEN		
						control.BasicControl[iMoverID].Para.StopDec		        := _Configuration.Dec; 
						control.BasicControl[iMoverID].Para.Gap					:= _Configuration.Gap; 
						control.BasicControl[iMoverID].Command.Stop := TRUE;	
					END_IF
			END_FOR
		END_IF 
		iHaltSequence														:= 10;
	ELSE
		iHaltSequence														:= 20;
	END_IF
	
	10://延迟等待动子全部停止
		tonResetStopCmd(IN:=TRUE,PT:=T#500MS);
		IF THIS^.stMoversReadyToLeave.List[0] >0 AND  tonResetStopCmd.Q THEN   
		j																		:=stMoversReadyToLeave.List[0];
		IF j>0 THEN 	 
			FOR i:= 1TO j  DO
					iMoverID :=  stMoversReadyToLeave.List[i];			
					IF	iMoverID > 0 THEN		
						control.BasicControl[iMoverID].Command.Stop := FALSE;	
					END_IF
			END_FOR
		END_IF 
		iHaltSequence														:= 20;
	END_IF
	
	20:
		M_Halt := TRUE;
		iProcessSequence := 20;
END_CASE
