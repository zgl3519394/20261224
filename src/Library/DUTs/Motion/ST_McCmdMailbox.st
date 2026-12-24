// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Motion/ST_McCmdMailbox
// === DECLARATION ===
/// 指令邮箱：写入顺序 nSeqBegin -> stData -> nSeqEnd（序列锁，跨任务无撕裂）
TYPE ST_McCmdMailbox :
STRUCT
	nSeqBegin: UDINT;
	stData: ST_McCmdData;
	nSeqEnd: UDINT;
END_STRUCT
END_TYPE

