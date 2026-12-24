// PATH: _root/Device/Plc Logic/Application/POUs/020Interface/Alarm
// === DECLARATION ===
PROGRAM Alarm
VAR CONSTANT
	MESSAGE_BUFFER : UINT := 10;
END_VAR
VAR
	fault_message : fault_msg_typ;
	fault_cmd : fault_cmd_typ;
	track_fault_message: ARRAY [0..MESSAGE_BUFFER-1] OF fault_msg_typ;
	lane_fault_message: ARRAY [0..MESSAGE_BUFFER-1] OF fault_msg_typ;
	mover_fault_message: ARRAY [0..MESSAGE_BUFFER-1] OF fault_msg_typ;
	ferry_fault_message: ARRAY [0..MESSAGE_BUFFER-1] OF fault_msg_typ;
	wsc_fault_message: ARRAY [0..MESSAGE_BUFFER-1] OF fault_msg_typ;
	fault_message_buffer: ARRAY [0..MESSAGE_BUFFER*10-1] OF fault_msg_typ;
	sum_message_count:UINT;
	cyclic_count:UINT;
	move_error_count:UINT;
	ferry_error_count:UINT;
	i:UINT;
	AlarmDelay : TON;
END_VAR
VAR
    uiExTraceCycles : UINT;
    xExTrace : BOOL;
END_VAR
// === IMPLEMENTATION ===
IF uiExTraceCycles < 1502 THEN uiExTraceCycles := uiExTraceCycles + 1; END_IF;
	xExTrace := (uiExTraceCycles <= 2) OR (uiExTraceCycles = 1500) OR (uiExTraceCycles = 1501);
IF xExTrace THEN F_ExDeviceTrace('Alarm enter'); END_IF;
sum_message_count := 0;
move_error_count := 0;
ferry_error_count := 0;
AlarmDelay.IN := TRUE;
IF NOT control.SimulationMode THEN
	FOR i:=1 TO config.MAX_TRANSFER BY 1 DO 
		IF Control.TransferBasicStatus[i].Status.ErrorID <> 0 THEN
			ferry_fault_message[i].fault_code := UDINT_TO_UINT(Control.TransferBasicStatus[i].Status.ErrorID);
			ferry_fault_message[i].owener_id := i;
			ferry_error_count := ferry_error_count + 1;
		END_IF
	END_FOR
	
	FOR i:=1 TO Control.ActiveMoverCount BY 1 DO 
		IF Control.BasicStatus[i].Status.ErrorID <> 0 AND move_error_count < 10 THEN
			mover_fault_message[move_error_count].fault_code := UDINT_TO_UINT(Control.BasicStatus[i].Status.ErrorID);
			mover_fault_message[move_error_count].owener_id := i;
			move_error_count := move_error_count+1;
		END_IF 
	END_FOR
	
END_IF

FOR i:=0 TO MESSAGE_BUFFER-1 BY 1 DO
	IF GVL_FTS_Status.TrackAlarm.fault_message[i].fault_code <> 0 THEN
		fault_message_buffer[sum_message_count].fault_code := GVL_FTS_Status.TrackAlarm.fault_message[i].fault_code;
		fault_message_buffer[sum_message_count].owener_id := GVL_FTS_Status.TrackAlarm.fault_message[i].owner_id;
		sum_message_count := sum_message_count+1;

    END_IF	
END_FOR

FOR i:=0 TO MESSAGE_BUFFER-1 BY 1 DO
	IF GVL_FTS_Status.LaneAlarm.fault_message[i].fault_code <> 0 THEN
		fault_message_buffer[sum_message_count].fault_code := GVL_FTS_Status.LaneAlarm.fault_message[i].fault_code;
		fault_message_buffer[sum_message_count].owener_id := GVL_FTS_Status.LaneAlarm.fault_message[i].owner_id;
		sum_message_count := sum_message_count+1;

    END_IF	
END_FOR

FOR i:=0 TO MESSAGE_BUFFER-1 BY 1 DO
	IF move_error_count = 0 THEN
		mover_fault_message[i].fault_code := 0;
		mover_fault_message[i].owener_id := 0;
	END_IF
	IF mover_fault_message[i].fault_code <> 0 THEN
		fault_message_buffer[sum_message_count].fault_code := mover_fault_message[i].fault_code;
		fault_message_buffer[sum_message_count].owener_id := mover_fault_message[i].owener_id;
		sum_message_count := sum_message_count+1;
	ELSE
		EXIT;
    END_IF	
END_FOR

FOR i:=0 TO MESSAGE_BUFFER-1 BY 1 DO
	IF ferry_fault_message[i].fault_code <> 0 THEN
		fault_message_buffer[sum_message_count].fault_code := ferry_fault_message[i].fault_code;
		fault_message_buffer[sum_message_count].owener_id := ferry_fault_message[i].owener_id;
		sum_message_count := sum_message_count+1;
	ELSE
		EXIT;
    END_IF	
END_FOR

FOR i:=0 TO MESSAGE_BUFFER-1 BY 1 DO
	IF wsc_fault_message[i].fault_code <> 0 THEN
		fault_message_buffer[sum_message_count].fault_code := wsc_fault_message[i].fault_code;
		fault_message_buffer[sum_message_count].owener_id := wsc_fault_message[i].owener_id;
		sum_message_count := sum_message_count+1;
	ELSE
		EXIT;
    END_IF	
END_FOR
//伺服故障，虚拟轴下使能，接驳轴故障
IF GVL_FTS_Status.TrackAlarm.fault_message[0].fault_code <> 0 OR ferry_error_count > 0 THEN
	FOR i:=1 TO control.ActiveMoverCount BY 1 DO
		control.BasicControl[i].Command.Power := FALSE;
	END_FOR
	FOR i:=1 TO config.MAX_TRANSFER BY 1 DO 
		control.TransferBasicControl[i].Command.Power := FALSE;
	END_FOR

END_IF 	
//滚动显示报警代码
IF cyclic_count < sum_message_count AND AlarmDelay.Q  THEN
	fault_message.fault_code := fault_message_buffer[cyclic_count].fault_code;
	fault_message.owener_id := fault_message_buffer[cyclic_count].owener_id;
	cyclic_count := cyclic_count+1;
ELSE
	cyclic_count := 0;
END_IF

IF sum_message_count = 0 THEN
	fault_message.fault_code := 0;
	fault_message.owener_id := 0;
END_IF

IF fault_cmd.valid = 1 THEN
	fault_cmd.ready := 1;
	CASE fault_cmd.cmd OF 
		1://复位指令
			control.SysControl.Command.reset_track := TRUE;
			control.WscControlWord.3 := TRUE;
			ClearAllAlarmInfo();
		99://急停指令
			control.SysControl.Command.e_stop := TRUE;
	END_CASE
	fault_cmd.cmd := 0;
ELSE
	fault_cmd.ready := 0;
END_IF
AlarmDelay(PT:=T#20S);
IF xExTrace THEN F_ExDeviceTrace('Alarm end'); END_IF;
