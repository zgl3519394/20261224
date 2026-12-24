// PATH: _root/Device/Plc Logic/Application/POUs/020Interface/HItf/CheckPara
// === IMPLEMENTATION ===
IF CheckFun.checkReset OR CheckFun.checkStop THEN
	CheckFun.checkReset := FALSE;
	CheckFun.checkStop := FALSE;
	FOR i:= 0 TO MAX_SDO_BUFFER - 1 BY 1 DO
		HMISdo.sdo_read_buffer[i].index := 0;
	END_FOR
	check_para_step := 0;
END_IF

CASE check_para_step OF//校验参数
	0://准备启动参数
		IF CheckFun.checkStart THEN
			CheckFun.checkStart := FALSE;
			check_para_step := 1;
		END_IF
		
	1://复位所有校验结果
		CheckFun.checkStatus.readIsDone := FALSE;
		CheckFun.checkStatus.checkIsDone := FALSE;
		CheckFun.checkStatus.checkIsAllOK := 0;
		FOR i:= 1 TO 199 BY 1 DO
			CheckFun.checkStatus.paraStatus[i]:= 0;
			CheckFun.checkStatus.paraDate[i,1]:= 0;
			CheckFun.checkStatus.paraDate[i,2]:= 0;
			CheckFun.checkStatus.paraDate[i,3]:= 0;
			CheckFun.checkStatus.paraDate[i,4]:= 0;
			CheckFun.checkStatus.paraDate[i,5]:= 0;
		END_FOR
		memset(ADR(CheckFunSDOBuffer[1]),0,SIZEOF(CheckFunSDOBuffer));
		check_para_num := 0;
		check_para_step := 2;
		
	2://检查校验的参数个数
		FOR i:=1 TO 5 BY 1 DO
			IF CheckFunStandardPar[i].index <> 0 THEN
				check_para_num := check_para_num+1;
			ELSE
				EXIT;
  			END_IF
		END_FOR
		IF check_para_num > 0 THEN
			check_para_step := 10;
		ELSE
			check_para_step := 0;
		END_IF
	
		
	10://检查待校验的参数，参数预设好，准备开始
	check_sum_count := 0;
	IF start_index >0  AND end_num < 200 THEN
		FOR i:= 0 TO end_num-1 BY 1 DO
			FOR j := 1 TO   check_para_num BY 1 DO
				m := i*check_para_num +j;
				CheckFunSDOBuffer[m].slave_addr := i+start_index+1000;
				CheckFunSDOBuffer[m].index := CheckFunStandardPar[j].index;
				CheckFunSDOBuffer[m].subindex := CheckFunStandardPar[j].subindex;
				CheckFunSDOBuffer[m].data_len := 4;
				check_sum_count := check_sum_count+1;
			END_FOR
		END_FOR
		m := 1;
		j := 1;
		check_lane_num := 1;
		check_para_step := 12;
	ELSE
		check_para_step := 0;
	END_IF
	
	12://准备开始写入
	check_read_sdo_index := 0;
	FOR i:= 0 TO MAX_SDO_BUFFER-1 BY 1 DO
		IF m > check_sum_count THEN
			EXIT;
		END_IF
		IF CheckFunSDOBuffer[m].index = 0 THEN
			EXIT;//退出循环
		END_IF
		HMISdo.sdo_read_buffer[i].slave_addr := CheckFunSDOBuffer[m].slave_addr;
		HMISdo.sdo_read_buffer[i].index := CheckFunSDOBuffer[m].index;
		HMISdo.sdo_read_buffer[i].subindex := CheckFunSDOBuffer[m].subindex;
		HMISdo.sdo_read_buffer[i].data_len := CheckFunSDOBuffer[m].data_len;
		m := m + 1;
		check_read_sdo_index := check_read_sdo_index+1;
	END_FOR
	check_read_sdo_state_index := 0;
	check_para_step := 13;
	
	13://等待读取返回
		IF HMISdo.sdo_read_state[check_read_sdo_state_index].state = SDO_DONE  THEN
			CheckFunSDOBuffer[j].data := HMISdo.sdo_read_state[check_read_sdo_state_index].data;
			HMISdo.sdo_read_buffer[check_read_sdo_state_index].index := 0;
 			IF check_read_sdo_state_index < check_read_sdo_index THEN
				check_read_sdo_state_index := check_read_sdo_state_index+1;
				j := j+1; 
			END_IF
		ELSIF HMISdo.sdo_read_state[check_read_sdo_state_index].error_id <> 0 THEN
			CheckFunSDOBuffer[j].data := 0;
			HMISdo.sdo_read_buffer[check_read_sdo_state_index].index := 0;
			IF check_read_sdo_state_index < check_read_sdo_index THEN
				check_read_sdo_state_index := check_read_sdo_state_index+1;
				j:=j+1; 
			END_IF
		END_IF
		IF check_read_sdo_state_index = check_read_sdo_index THEN
			check_para_step := 14;
		END_IF
		
	14://等待参数复位
		IF HMISdo.sdo_read_state[check_read_sdo_state_index-1].state = 0 THEN
			IF j > check_sum_count THEN
				CheckFun.checkStatus.readIsDone := TRUE;
				check_para_step := 20;
			ELSE
				check_para_step := 12;
			END_IF
		END_IF
		
	20://开始校验数据
		FOR i:= 0 TO end_num-1 BY 1 DO
			FOR j := 1 TO  check_para_num BY 1 DO
				m := i*check_para_num +j;
				IF CheckFunSDOBuffer[m].data = CheckFunStandardPar[j].data THEN
					CheckFun.checkStatus.paraStatus[i+1] := CheckFun.checkStatus.paraStatus[i+1]+1;
				END_IF
				CheckFun.checkStatus.paraDate[i+1,j]:= CheckFunSDOBuffer[m].data;
			END_FOR
			IF CheckFun.checkStatus.paraStatus[i+1] = check_para_num THEN
				CheckFun.checkStatus.checkIsAllOK := CheckFun.checkStatus.checkIsAllOK+1;
			END_IF
		END_FOR
		check_para_step := 21;
		
	21:
		CheckFun.checkStatus.checkIsDone := TRUE;
		check_para_step := 0;
END_CASE
