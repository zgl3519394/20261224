// PATH: _root/Device/Plc Logic/Application/POUs/MAIN/DynamicUpdataMover
// === IMPLEMENTATION ===
CASE dynamicMoverStep OF 
	0://等待扫描指令
		IF control.TrackService.Command.scan_road THEN
			FOR i:=1 TO Control.ActiveMoverCount BY 1 DO
				oldActiveStatus[i] := Control.BasicStatus[i].Status.MonitorStatus.1;
			END_FOR
			control.TrackService.Status.scan_status := 0;
			TrackAction.DynamicAddMover(control.TrackService.Para.road_id,TRUE);
			control.TrackService.Command.scan_road := FALSE;
			bAddMoverFlag := TRUE;
			FOR i:=0 TO 9 BY 1 DO
				control.TrackService.Status.mover_id[i] := 0;
			END_FOR
		 dynamicMoverStep := 10;
		 
		ELSIF  control.TrackService.Command.delete_road THEN
			FOR i:=1 TO Control.ActiveMoverCount BY 1 DO
				oldActiveStatus[i] := Control.BasicStatus[i].Status.MonitorStatus.1;
			END_FOR
			control.TrackService.Status.delete_status := 0;
			TrackAction.DynamicDeleteMover(control.TrackService.Para.road_id,TRUE);
			bDeleteMoverFlag := TRUE;
			control.TrackService.Command.delete_road := FALSE;
			dynamicMoverStep := 10;
		END_IF
		
	10:
		dynamicMoverStep := 20;
		
	20:
		IF addMoverDelay.Q THEN
			FOR i:=1 TO Control.ActiveMoverCount BY 1 DO
				IF oldActiveStatus[i] <> Control.BasicStatus[i].Status.MonitorStatus.1 THEN
					control.TrackService.Status.mover_id[addMoverCount] := i;
					addMoverCount := addMoverCount+1;
					oldActiveStatus[i] := Control.BasicStatus[i].Status.MonitorStatus.1;
				END_IF
			END_FOR
			dynamicMoverStep := 30;	
		END_IF
		
		
	30:
		IF bAddMoverFlag THEN
			control.TrackService.Status.scan_status  := 1;
			bAddMoverFlag := FALSE;
			dynamicMoverStep := 0;
		ELSIF bDeleteMoverFlag THEN
			control.TrackService.Status.delete_status  := 1;
			bDeleteMoverFlag := FALSE;
			dynamicMoverStep := 0;
		END_IF
END_CASE
addMoverDelay(IN := bAddMoverFlag OR bDeleteMoverFlag,PT:=T#3S);
