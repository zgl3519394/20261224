// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Path/ST_PathRef
// === DECLARATION ===
TYPE ST_PathRef :
STRUCT
	bCalculateDone: BOOL;
	_nPathSegmentNum: UINT;
	///夹具长度*0.5
	fGap: LREAL;
	///夹具长度*0.5+gap
	fSetGap: LREAL;
	///成组内部gap   03.31
	fGroupInGap: LREAL;
	fSlaveGap: LREAL;
	fClampLength: LREAL;
	fDisMin: LREAL;
	fDistance: LREAL;
	fTargetPos: LREAL;
	///匀速段速度
	fSetVelocity: LREAL;
	fTargetVelocity: LREAL;
	///与上一任动子初始位置偏差
	fDealtInPos: LREAL;
	fTotalTime: LREAL;
	fVeloRatio: LREAL;
	///05.0改为3段
	aExecutablePath: ARRAY[0..2] OF ST_PathSegment;
	aSafePath: ARRAY[0..2] OF ST_PathSegment;
END_STRUCT
END_TYPE

