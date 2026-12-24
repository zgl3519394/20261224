// PATH: _root/Device/Plc Logic/Application/POUs/MAIN/Safety
// === IMPLEMENTATION ===
IF config.ACTIVE_EXIO THEN
	control.EmergencyStop := control.HwDiSign[2];
ELSE
	control.EmergencyStop := TRUE;
END_IF

CASE EstopStep OF
	EmergencyStop.WAIT_ESTOP_SIGN:
		cutPowerDelay.IN := FALSE;
		control.HwDoSign[0] := TRUE;
		control.EmergencyReset := FALSE;
		IF NOT control.EmergencyStop OR control.SysControl.Command.e_stop THEN
			EstopStep := EmergencyStop.STOP_ALL_AXIS;
		END_IF
	
	EmergencyStop.STOP_ALL_AXIS:
		FOR i:=1 TO Control.ActiveMoverCount BY 1 DO
			Control.BasicControl[i].Command.Stop := TRUE;
		END_FOR
		EstopStep := EmergencyStop.CUT_OFF_MAIN_POWER;
		
	EmergencyStop.CUT_OFF_MAIN_POWER:
		cutPowerDelay.IN := TRUE;
		IF cutPowerDelay.Q THEN
			FOR i:=1 TO Control.ActiveMoverCount BY 1 DO
				Control.BasicControl[i].Command.Stop := FALSE;
				Control.BasicControl[i].Command.Power := FALSE;
			END_FOR
			EstopStep := EmergencyStop.WAIT_RESET_COMMAND;
			control.HwDoSign[0] := FALSE;
		END_IF
		
	EmergencyStop.WAIT_RESET_COMMAND:
		FOR i:=1 TO Control.ActiveMoverCount BY 1 DO
			Control.BasicControl[i].Command.Power := FALSE;
		END_FOR
		IF control.EmergencyReset THEN
			IF control.EmergencyStop AND NOT control.SysControl.Command.e_stop THEN
				EstopStep := EmergencyStop.WAIT_ESTOP_SIGN;
			END_IF
			control.EmergencyReset := FALSE;
		END_IF
END_CASE
cutPowerDelay(PT:=T#5S);
