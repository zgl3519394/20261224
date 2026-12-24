// PATH: _root/Device/Plc Logic/Application/DUTs/FTS_typ/sys_command_typ
// === DECLARATION ===
TYPE sys_command_typ :
STRUCT
	enable_collision : BOOL;
	disable_collision : BOOL;
	reset_collision  :BOOL;
	stop_collision : BOOL;
	reset_track : BOOL;
	init_track : BOOL;
	remove_track : BOOL;
	e_stop : BOOL;//外部急停信号
	reset_system : BOOL; // Reserved for legacy HMI layout
	line_start:BOOL;
 	line_stop:BOOL;
  	line_estop:BOOL;
  	line_simulation:BOOL;
  	line_active:BOOL;
  	station_fresh:BOOL;
 	mover_fresh:BOOL;
  	system_fresh:BOOL;
  	track_fresh:BOOL;
  	coordinate_fresh:BOOL;
  	speed_limit_fresh:BOOL;
  	dsp_updata_pre_cmd:BOOL;
  	fpga_update_pre_cmd:BOOL;
  	dsp_updata_cmd:BOOL;
  	fpga_update_cmd : BOOL;
  	line_halt:BOOL;
  	lite_init_position:BOOL;
  	reserve3:BOOL;
  	reserve4:BOOL;
  	reserve5:BOOL;
  	reserve6:BOOL;
  	reserve7:BOOL;
  	reserve8:BOOL;
END_STRUCT
END_TYPE

