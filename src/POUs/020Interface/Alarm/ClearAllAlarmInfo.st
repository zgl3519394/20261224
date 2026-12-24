// PATH: _root/Device/Plc Logic/Application/POUs/020Interface/Alarm/ClearAllAlarmInfo
// === IMPLEMENTATION ===
FOR i:=0 TO MESSAGE_BUFFER-1 BY 1 DO
	track_fault_message[i].fault_code := 0;
	track_fault_message[i].owener_id := 0;
	lane_fault_message[i].fault_code := 0;
	lane_fault_message[i].owener_id := 0;
	mover_fault_message[i].fault_code := 0;
	mover_fault_message[i].owener_id := 0;
	ferry_fault_message[i].fault_code := 0;
	ferry_fault_message[i].owener_id := 0;
END_FOR
