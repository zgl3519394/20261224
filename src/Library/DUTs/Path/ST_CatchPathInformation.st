// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Path/ST_CatchPathInformation
// === DECLARATION ===
TYPE ST_CatchPathInformation :
STRUCT
	///匀速速度
	fVelocity_1: LREAL;
	///最大速度
	fVelocity_2: LREAL;
	///追赶速度
	fVelocity_3: LREAL;
	fTa: LREAL;
	fTv: LREAL;
	fTd: LREAL;
	fTotalTime: LREAL;
	///与前任动子初始位置偏差
	fDealtInPos: LREAL;
	///期望速度
	fExVelocity: LREAL;
END_STRUCT
END_TYPE

