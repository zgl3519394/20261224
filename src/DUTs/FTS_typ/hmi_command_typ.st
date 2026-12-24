// PATH: _root/Device/Plc Logic/Application/DUTs/FTS_typ/hmi_command_typ
// === DECLARATION ===
TYPE hmi_command_typ :
STRUCT
	track_power : BOOL;
	track_power_off : BOOL;
	track_reset : BOOL;
	track_remove : BOOL;
	track_init : BOOL;
	move_absolute : BOOL; (*move to an defined position*)
	move_additive : BOOL; (*move a defiened distance*)
	move_velocity : BOOL; (*start a movement with a defiened velocity*)
	move_halt : BOOL; (*stop every active movement*)
	move_stop : BOOL; (*stop every active movement as long as is set*)
	move_jogpos : BOOL; (*move in positive direction as long as is set*)
	move_jogneg : BOOL; (*move in negative direction as long as is set*)
	line_start : BOOL;
 	line_stop : BOOL;
 	line_halt : BOOL;
 	line_estop : BOOL;
    line_simulation : BOOL;
	line_active : BOOL;
    station_fresh:BOOL;
    mover_fresh:BOOL;
    system_fresh:BOOL;
    track_fresh:BOOL;
	e_stop :BOOL;//HMI界面的急停信号，暂时不使用
	coordinate_fresh :BOOL;
	mover_power :BOOL;
	mover_power_off :BOOL;
	speed_limit_fresh :BOOL;
	restart :BOOL;
	reserve7 :BOOL;
	reserve8 :BOOL;
	reserve9 :BOOL;
	reserve10 :BOOL;
END_STRUCT
END_TYPE

