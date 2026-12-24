// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Station/M_Halt
// === DECLARATION ===
METHOD M_Halt : BOOL;
VAR_INPUT
END_VAR

// === IMPLEMENTATION ===
CASE iHaltSequence OF
	0:
	M_Halt := FALSE;
	tonResetStopCmd(IN:=FALSE);
	IF _MoversInLocation.List[0]>0 	THEN   
		j																		:=_MoversInLocation.List[0];
		IF j>0 THEN 	 
			FOR i:= 1TO j  DO
					iMoverID :=  _MoversInLocation.List[i];		
					IF	iMoverID > 0 THEN			
						control.BasicControl[iMoverID].Para.StopDec		        := ConfigurationAct.Dec; 
						control.BasicControl[iMoverID].Para.Gap					:= ConfigurationAct.Gap; 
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
		IF _MoversInLocation.List[0]>0 AND  tonResetStopCmd.Q THEN   
		j																		:=_MoversInLocation.List[0];
		IF j>0 THEN 	 
			FOR i:= 1TO j  DO
					iMoverID :=  _MoversInLocation.List[i];			
					IF	iMoverID > 0 THEN		
						control.BasicControl[iMoverID].Command.Stop := FALSE;
					END_IF	
			END_FOR
		END_IF 
		iHaltSequence														:= 20;
	END_IF
	
	20:
		M_Halt := true;
		IF _MoversInLocation.P_NumInList=ConfigurationAct.NumPositions THEN
			iProcessSequence													:= 30;	//判断区域内动子到位
		ELSE
			iProcessSequence													:= 10;	//需要拉入新的动子
		END_IF
END_CASE
