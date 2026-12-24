// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Motion/ST_McAxisExt
// === DECLARATION ===
TYPE ST_McAxisExt :
STRUCT
	/// 慢任务写
	stCmd: ST_McCmdMailbox;
	/// 快任务写
	stStatus: ST_McStatus;
	/// 快任务内部
	stShared: ST_McShared;
END_STRUCT
END_TYPE

