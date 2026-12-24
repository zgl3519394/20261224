// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Motion/ST_McStatus
// === DECLARATION ===
/// 快任务写，慢任务读
TYPE ST_McStatus :
STRUCT
	nLatchedSeq: UDINT;
	nDoneSeq: UDINT;
	nErrorSeq: UDINT;
	nAbortSeq: UDINT;
	nErrorId: UDINT;
	eActiveType: E_McCmdType;
	bBusy: BOOL;
	bInVelocity: BOOL;
	bStandstill: BOOL;
	/// 屏障突变，减速度超过指令减速度（最大 nMaxDecRatio 倍）
	bEmergency: BOOL;
	/// 当前速度受前后动子限制
	bBarrierLimited: BOOL;
	/// 前/后动子实际位置偏离规划（堵转、跟随误差等）
	bFaultAhead: BOOL;
	bFaultBehind: BOOL;
	nAheadId: UINT;
	nBehindId: UINT;
	/// 本体间实际间隙 um（实际位置）
	fGapAhead: LREAL;
	fGapBehind: LREAL;
	/// 本动子路径坐标中的屏障（原始规划 s 的停止点不得越过）
	fBarrierPos: LREAL;
	fBarrierNeg: LREAL;
	/// 本动子实际位置（路径坐标，观测器输出）
	fActS: LREAL;
	bActValid: BOOL;
	fRawS: LREAL;
	fRawV: LREAL;
	fOutS: LREAL;
	fOutV: LREAL;
	fTargetS: LREAL;
	/// 诊断：输出到实际位置的跟随滞后时间 s（匀速时测得，用于整定 stParam.fLagTime）
	fLagEstimate: LREAL;
	nEmgCount: UDINT;
	nFrameSegCount: UINT;
	/// 反馈丢失（nRoadID 无效），继续作为障碍保留（宽限内按其规划推算，到期后为最早可能停止点）
	bLost: BOOL;
	fLostTime: LREAL;
	nLostEvents: UDINT;
	/// 诊断：丢失后又恢复的最长丢失时间 s（用于整定 stParam.fLostGraceTime）
	fLostTimeMax: LREAL;
	/// 诊断：实际位置值多久没变化 s
	fFbAge: LREAL;
	/// 诊断：运动中实际位置两次变化的最大间隔 s（≈ 反馈更新周期，用于整定 stParam.fFbStaleTime）
	fFbIntervalMax: LREAL;
	/// 诊断：本动子跟随误差 |期望实际位置 - 观测实际位置| um 及其最大值（用于整定 fMargin / fResTol）
	fTrackErr: LREAL;
	fTrackErrMax: LREAL;
	/// 跟随误差超过 stParam.fTrackErrLimit：插补器急停并中止当前指令（指令 FB 报 CommandAborted）
	bTrackFault: BOOL;
	nTrackFaults: UDINT;
	/// 实际位置所在的 road 不在本动子的运动坐标系及其相邻 road 内（例如寻路选了摆渡车没有对接的那条道）。
	/// 运动中持续超过 stParam.fLostGraceTime 时按跟随误差超限处理：急停并中止指令
	bOffPath: BOOL;
END_STRUCT
END_TYPE

