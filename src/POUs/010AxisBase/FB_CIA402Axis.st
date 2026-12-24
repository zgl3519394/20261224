// PATH: _root/Device/Plc Logic/Application/POUs/010AxisBase/FB_CIA402Axis
// === DECLARATION ===
FUNCTION_BLOCK FB_CIA402Axis
VAR_IN_OUT
	BasicControl : basic_typ;
	BasicStatus : basic_feedback_typ;
	vxAxis: St_Axis;
	cia402 : cia402_interface;
	
	
END_VAR
VAR_INPUT
	fRatio  :REAL:=1;        //11.12
	fCircleLengh :REAL:=1;   //11.12
	fEncodePlus  :REAL:=1;
END_VAR


VAR
	wStatusMark :WORD := 16#006F;
	whome_done_status : WORD:= 16#1400;
 	whome_error_status : WORD:= 16#2000;
	wphasing_status : WORD:= 16#0080;
	wphasing_status_and : WORD;
	whome_status_and : WORD;
	wStatus :WORD;
	wControl : WORD;
	wStatusAnd :WORD;
	control_mode : SINT;
	StatusMachine : cia402State_enum;
	home_step : UINT;
	delay_time_count : UDINT;
	phasing_done_flag : BOOL;
END_VAR
VAR CONSTANT
	STATUSWORD_NOTREADYTOSWITCHON : WORD := 16#0000;
	STATUSWORD_SWITCHEDONDISABLED_1 : WORD := 16#0040;
	STATUSWORD_SWITCHEDONDISABLED_2 : WORD := 16#0060;
	STATUSWORD_READYTOSWITCHON : WORD := 16#0021;
	STATUSWORD_SWITCHEDON : WORD := 16#0023;
	STATUSWORD_OPERATIONENABLED : WORD := 16#0027;
	STATUSWORD_QUICKSTOPACTIVE : WORD := 16#0007;
	STATUSWORD_FAULTREACTIONACTIVE : WORD := 16#000F;
	STATUSWORD_FAULT_1 : WORD := 16#0008;
	STATUSWORD_FAULT_2 : WORD := 16#0028;
	CYCLIC_POSITION_MODE : SINT:= 8;
	HOME_MODE : SINT:= 6;
	wait_home_command : USINT := 0;
	switch_home_mode : USINT := 1;
	wait_homing : USINT := 2;
	homing_done : USINT := 3;
	stop_home : USINT := 4;
	wait_stop_home : USINT := 5;
	homing_error : USINT := 99;
END_VAR

// === IMPLEMENTATION ===
wStatus := UINT_TO_WORD(cia402.txPDO._0x6041);
wStatusAnd := wStatus AND wStatusMark; 
wphasing_status_and := wStatus AND wphasing_status;
IF BasicStatus.Status.MonitorStatus.12 THEN
	IF NOT(wphasing_status_and = wphasing_status) THEN
		phasing_done_flag := TRUE;
	END_IF
ELSE
	phasing_done_flag := TRUE;
END_IF 


CASE wStatusAnd OF
	STATUSWORD_NOTREADYTOSWITCHON:
		StatusMachine:= cia402State_enum.STATUS_NOT_READY_TO_SWITCH_ON;
		
	STATUSWORD_SWITCHEDONDISABLED_1:
		StatusMachine:= cia402State_enum.STATUS_SWITCH_ON_DISABLE;
		
	STATUSWORD_SWITCHEDONDISABLED_2:
		StatusMachine:= cia402State_enum.STATUS_SWITCH_ON_DISABLE;
		
	STATUSWORD_READYTOSWITCHON:
		StatusMachine:= cia402State_enum.STATUS_READY_TO_SWITCH_ON;
		
	STATUSWORD_SWITCHEDON:
		StatusMachine:= cia402State_enum.STATUS_SWITCH_ON;
		
	STATUSWORD_OPERATIONENABLED:
		StatusMachine:= cia402State_enum.STATUS_OPERATION_ENABLE;
		
	STATUSWORD_QUICKSTOPACTIVE:
		StatusMachine:= cia402State_enum.STATUS_QUICK_STOP_ACTIVE;
		
	STATUSWORD_FAULTREACTIONACTIVE:
		StatusMachine:= cia402State_enum.STATUS_FAULTRE_ACTION_ACTIVE;
		
	STATUSWORD_FAULT_1:
		StatusMachine:= cia402State_enum.STATUS_FAULTRE_ACTIVE;
		
	STATUSWORD_FAULT_2:
		StatusMachine:= cia402State_enum.STATUS_FAULTRE_ACTIVE;
END_CASE

CASE StatusMachine OF 
	Cia402State_enum.STATUS_NOT_READY_TO_SWITCH_ON:
		control_mode := CYCLIC_POSITION_MODE;
		cia402.rxPDO._0x607A := cia402.txPDO._0x6064;
		wControl := 6;
	
	Cia402State_enum.STATUS_SWITCH_ON_DISABLE:
		control_mode := CYCLIC_POSITION_MODE;
		cia402.rxPDO._0x607A := cia402.txPDO._0x6064;
		wControl := 6;
	
	Cia402State_enum.STATUS_READY_TO_SWITCH_ON:
		cia402.rxPDO._0x607A := cia402.txPDO._0x6064;
		IF BasicControl.Command.Power THEN
			wControl := 7;
		ELSE
			wControl := 6;	
		END_IF
		
	Cia402State_enum.STATUS_SWITCH_ON:
		cia402.rxPDO._0x607A := cia402.txPDO._0x6064;
		IF BasicControl.Command.Power THEN
			wControl := 15;
		ELSE
			wControl := 6;	
		END_IF
		
	Cia402State_enum.STATUS_OPERATION_ENABLE:
		
		IF phasing_done_flag AND BasicStatus.Status.MonitorStatus.14 AND BasicStatus.Status.MonitorStatus.15  THEN
			//cia402.rxPDO._0x607A := LREAL_TO_DINT(vxAxis.stNcToPlc.fSetPos);
			
			cia402.rxPDO._0x607A := LREAL_TO_DINT(vxAxis.stNcToPlc.fSetPos*fEncodePlus*fRatio/fCircleLengh);
		END_IF
		

		IF BasicControl.Command.Power THEN
			wControl := wControl OR 16#000F;
		ELSE
			wControl := 6;	
		END_IF
		
	Cia402State_enum.STATUS_QUICK_STOP_ACTIVE:
	;
	
	Cia402State_enum.STATUS_FAULTRE_ACTION_ACTIVE:
		BasicControl.Command.Power := FALSE;
	
	
	Cia402State_enum.STATUS_FAULTRE_ACTIVE:
		BasicStatus.Status.ErrorID := cia402.txPDO._0x603F;
		IF basiccontrol.Command.ErrorAcknowledge THEN
			wControl := wControl OR 16#0080;
		END_IF
		BasicControl.Command.Power := FALSE;
END_CASE

CASE home_step OF
	wait_home_command:
		 IF phasing_done_flag AND BasicStatus.Status.MonitorStatus.13  AND StatusMachine = Cia402State_enum.STATUS_OPERATION_ENABLE THEN
			control_mode := HOME_MODE;
			home_step := switch_home_mode;
		END_IF
		
	switch_home_mode:
		cia402.rxPDO._0x607A := cia402.txPDO._0x6064;
		IF (cia402.txPDO._0x6061 = HOME_MODE) THEN
			wControl := wControl OR 16#0010;
			delay_time_count := delay_time_count+1;
		END_IF
		
		IF delay_time_count > 500 THEN
			delay_time_count := 0;
			home_step := wait_homing;
		END_IF
		
		IF NOT(BasicStatus.Status.MonitorStatus.13) THEN
			delay_time_count := 0;
			home_step := stop_home;
		END_IF
					
	wait_homing:
		cia402.rxPDO._0x607A := cia402.txPDO._0x6064;
		whome_status_and := whome_done_status AND wStatus;
		IF(whome_status_and = whome_done_status) THEN
			delay_time_count := delay_time_count + 1;
		END_IF
		IF delay_time_count> 100 THEN
			home_step := homing_done;
			delay_time_count := 0;
		END_IF
		whome_status_and := whome_error_status AND wStatus;
		
		IF (whome_status_and = whome_error_status) THEN
			home_step := homing_error;
		END_IF
		
		IF NOT(BasicStatus.Status.MonitorStatus.13) THEN
			delay_time_count := 0;
			home_step := stop_home;
		END_IF
		
	homing_done:
		cia402.rxPDO._0x607A := cia402.txPDO._0x6064;
		basiccontrol.Para.HomePosition := cia402.txPDO._0x6064;
		wControl := wControl AND 16#FFEF;
		BasicStatus.Status.MonitorStatus.14 := TRUE;
		control_mode := CYCLIC_POSITION_MODE;
		home_step := wait_home_command;
		
	stop_home:
		cia402.rxPDO._0x607A := cia402.txPDO._0x6064;
		wControl := wControl AND 16#FFEB;
		IF delay_time_count > 500 THEN
			delay_time_count := 0;
			home_step := wait_stop_home;
		ELSE
			delay_time_count := delay_time_count+1;
		END_IF
		
	wait_stop_home:
		cia402.rxPDO._0x607A := cia402.txPDO._0x6064;
		control_mode := CYCLIC_POSITION_MODE;
		wControl := wControl OR 16#FFF4;
		home_step := wait_home_command;
		
		
	homing_error:
		control_mode := CYCLIC_POSITION_MODE;
		wControl := wControl AND 16#FFEF;
		IF basiccontrol.Command.ErrorAcknowledge THEN
			home_step := wait_home_command;
		END_IF
		
END_CASE
cia402.rxPDO._0x6040 := wControl;
cia402.rxPDO._0x6060 := control_mode;
//BasicStatus.Status.ActPosition := cia402.txPDO._0x6064;
BasicStatus.Status.ActPosition := DINT_TO_REAL(cia402.txPDO._0x6064)*fCircleLengh/(fEncodePlus*fRatio);
BasicStatus.Status.ActVelocity := cia402.txPDO._0x606C;
