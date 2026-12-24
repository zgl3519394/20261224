// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Motion/ST_McShared
// === DECLARATION ===

/// 快任务内部：插补器发布给交通管理器的本周期数据
TYPE ST_McShared :
STRUCT
	bV2: BOOL;
	/// 插补器最近一次运行时的 GVL_Motion.nCoreCycle（交通管理器据此判断该轴上一周期是否被调用）
	nGenCycle: UDINT;
	bEnabled: BOOL;
	nRawRoad: UINT;
	fRawPos: LREAL;
	/// road 本地方向的速度
	fRawVel: LREAL;
	/// road 本地方向的原始规划加速度（S 型时由插补器给出，T 型时为相邻两周期速度差）
	fRawAcc: LREAL;
	/// 本周期按 S 型规划时的加加速度，T 型为 0（交通管理器据此选择停止距离模型）
	fJerk: LREAL;
	nOutRoad: UINT;
	fOutPos: LREAL;
	fOutVel: LREAL;
	fDec: LREAL;
	fDecEmg: LREAL;
	fGap: LREAL;
	bNoCollision: BOOL;
	stFrame: ST_McFrame;
	stLink: ST_McLink;
	nHistIdx: UINT;
	aHistRoad: ARRAY[0..GVL_Motion.cMaxLag - 1] OF UINT;
	aHistPos: ARRAY[0..GVL_Motion.cMaxLag - 1] OF LREAL;
END_STRUCT
END_TYPE

