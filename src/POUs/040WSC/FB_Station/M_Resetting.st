// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Station/M_Resetting
// === DECLARATION ===
METHOD M_Resetting : BOOL
VAR_INPUT
END_VAR

// === IMPLEMENTATION ===
IF iResettingSequence = 0 THEN
    tonPowerOn(IN := FALSE, PT := T#2S);
    ConfigurationAct := ConfigurationSet;
END_IF;

IF iResettingSequence <= 20 THEN
        IF (_MoversInLocation.List[0] > ConfigurationAct.NumPositions)
            OR (ConfigurationAct.NumPositions < 1)
            OR (ConfigurationAct.NumPositions > 10) THEN
            IF NOT xResetCapacityLogged THEN
                F_ExDeviceTrace(CONCAT(CONCAT(CONCAT(CONCAT(CONCAT('WSC station ', INT_TO_STRING(iResetStationNumber)), ' reset blocked: movers='),
                    INT_TO_STRING(_MoversInLocation.List[0])), ' positions='),
                    INT_TO_STRING(ConfigurationAct.NumPositions)));
                xResetCapacityLogged := TRUE;
            END_IF;
            M_Resetting := FALSE;
            RETURN;
        END_IF;
        xResetCapacityLogged := FALSE;
END_IF;

CASE iResettingSequence OF	

0:
	M_Resetting := FALSE;	
	IF _MoversInLocation.List[0]>0 	THEN   
		j																		:=_MoversInLocation.List[0];
		IF j>0 THEN 	 
			FOR i:= 1TO j  DO
					iMoverID :=  _MoversInLocation.List[i];				
					IF iMoverID > 0 THEN
						control.BasicControl[iMoverID].Command.Power := TRUE;
					END_IF
			END_FOR
		END_IF 
		iResettingSequence														:= 10;
	ELSE
		iResettingSequence														:= 30;
	END_IF
	
10:
	tonPowerOn(IN:=TRUE,PT:=T#2S);
	IF tonPowerOn.Q THEN
		iResettingSequence								:= 20;
	END_IF
	
20:
	IF _MoversInLocation.List[0]>0 	THEN   
		j																		:=_MoversInLocation.List[0];
		IF j>0 THEN 	 
			FOR i:= 1TO j  DO
					iMoverID :=  _MoversInLocation.List[i];				
					control.BasicControl[iMoverID].Para.Acceleration		:= ConfigurationAct.Acc; 
					control.BasicControl[iMoverID].Para.Deceleration		:= ConfigurationAct.Dec; 
					control.BasicControl[iMoverID].Para.Gap					:= ConfigurationAct.Gap; 
					control.BasicControl[iMoverID].Para.Velocity 			:= ConfigurationAct.Velo; 				 
					control.BasicControl[iMoverID].Para.Postion				:= ConfigurationAct.PositionsPara[ConfigurationAct.NumPositions+1-i].Data; 
					control.BasicControl[iMoverID].Para.Direction := 1;	
				IF control.BasicStatus[iMoverID].Status.ActPosition <  ConfigurationAct.PositionsPara[ConfigurationAct.NumPositions+1-i].Data-position_dead_zone
					OR  control.BasicStatus[iMoverID].Status.ActPosition >  ConfigurationAct.PositionsPara[ConfigurationAct.NumPositions+1-i].Data+position_dead_zone THEN
					control.BasicControl[iMoverID].Command.MoveAbsolute := TRUE;
				END_IF 	
			END_FOR
		END_IF 
		iResettingSequence														:= 30;
	END_IF
	
30:
		IF _MoversInLocation.P_NumInList=ConfigurationAct.NumPositions THEN
			iProcessSequence													:= 30;	//判断区域内动子到位
		ELSE
			iProcessSequence													:= 10;	//需要拉入新的动子
		END_IF
		M_Resetting := TRUE;
END_CASE
