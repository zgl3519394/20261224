// PATH: _root/Device/Plc Logic/Application/GVLs/SC_FTS
// === DECLARATION ===
{attribute 'qualified_only'}
VAR_GLOBAL
	CMD_FTS				: ARRAY[1..config.MAX_STATION] OF ST_SmallInterface;
	RET_FTS				: ARRAY[1..config.MAX_STATION] OF ST_SmallInterface;
	StationConfigration	: ARRAY[1..config.MAX_STATION] OF ST_StationConfiguration;
	CMD_FERRY_FTS		: ARRAY[1..config.MAX_TRANSFER] OF ST_SmallInterface;
	RET_FERRY_FTS		: ARRAY[1..config.MAX_TRANSFER] OF ST_SmallInterface;
	STA_FTS             : ARRAY[1..config.MAX_STATION] OF ST_StationInterface;
END_VAR
