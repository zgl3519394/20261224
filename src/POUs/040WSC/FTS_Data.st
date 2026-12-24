// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FTS_Data
// === DECLARATION ===
FUNCTION_BLOCK FTS_Data
VAR_INPUT
	bSimluationMode : BOOL;
END_VAR
VAR_OUTPUT
	ActQueueConfigration	 				:  ARRAY[1..config.MAX_STATION] OF  ST_QueueConfiguration;
	ActStationConfigration	 				:  ARRAY[1..config.MAX_STATION] OF   ST_StationConfiguration;
	ActFerryStationConfigration	 			:  ARRAY[1..config.MAX_TRANSFER] OF   ST_FerryStationConfiguration;
END_VAR
VAR
	i:INT;
	IsLoaded: BOOL;//加载完成
	bLoad: BOOL;
	iLoadFilesSequence : INT;
	sJsonRoot: SJsonValue;
	sJsonProp: SJsonValue;
	sJsonSubRoot: SJsonValue;
	sJsonSubProp: SJsonValue;

	fbJson: FB_JsonDomParser;//加载Json文件
END_VAR

// === IMPLEMENTATION ===
A_33PMDe();
