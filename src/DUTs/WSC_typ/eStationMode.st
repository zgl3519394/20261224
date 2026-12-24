// PATH: _root/Device/Plc Logic/Application/DUTs/WSC_typ/eStationMode
// === DECLARATION ===
{attribute 'qualified_only'}
{attribute 'strict'}
TYPE eStationMode :
(
	BYPASS_MODE		 					:= 0,
	STATION_MODE_POS				 	:= 1,//
	STATION_MODE_MULTIPOS				:= 2,
	STATION_MODE_VELO					:= 3,
	QUEUE_MODE							:= 4,
	BLOCK_MODE							:= 5,
	FERRY_MODE                          := 6,//普通接驳station
	T_MODE                          	:= 7,//T型模组Station
	MERGE_MODE                          := 8,//合流模组
	DIVERGE_MODE                        := 9,//分流模组 
	DISTANCE_MODE                       := 10,//变距模组
	GATEWARE_MODE                       := 11//门禁工站
);
END_TYPE

