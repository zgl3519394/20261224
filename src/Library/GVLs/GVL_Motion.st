// PATH: _root/Device/Plc Logic/Application/Library/GVLs/GVL_Motion
// === DECLARATION ===
VAR_GLOBAL
	/// V2 运动核参数（可在线修改）
	stParam: ST_McParam;
	/// 每个动子的 V2 扩展数据，下标 = 轴号 nAxisId
	aExt: ARRAY[1..GVL_MC.MAX_MOVER] OF ST_McAxisExt;
	/// 每个快周期 +1（每周期第一个被调用的 FTS_NCGenerator 负责；慢任务指令 FB 用它判断运动核是否在运行）
	nCoreCycle: UDINT;
	/// 各轴 ST_Axis 的地址，下标 = 轴号 nAxisId（FTS_NCGenerator 每次调用时登记）
	apAxis: ARRAY[1..GVL_MC.MAX_MOVER] OF POINTER TO ST_Axis;
	/// 已登记的最大轴号
	nMaxId: UINT;
	/// 诊断：同一轴号被两个不同的 ST_Axis 使用的次数（应为 0）
	nIdConflict: UDINT;
	/// 当前生效的滑动平均窗口（所有动子相同）；bWindowPending = nWindowSize 已改但还有动子在运动
	nWinActive: UINT;
	bWindowPending: BOOL;
	/// 操作命令（HMI/上层程序写）：bClearLost 上升沿清除丢失的动子（nClearLostId 指定轴号，0 = 全部）；bResetDiag 上升沿清除诊断最大值
	bClearLost: BOOL;
	nClearLostId: UINT;
	bResetDiag: BOOL;
	fCoreCycleTime: LREAL;
	/// 全局拓扑表：road 之间"哪一端接哪一端"。初始化时用 FC_TopoAdd 登记一次（例如读完 JSON 后）。
	/// 每条记录的 bActive = 该连接当前是否接通，默认 TRUE；摆渡 road 可用 FC_TopoSetConnected 按对接信号实时改写
	aTopo: ARRAY[1..cMaxTopo] OF ST_McLink;
	nTopoCount: UINT;
	/// 当前生效的连接（快任务写，诊断用）
	aActiveLink: ARRAY[1..cMaxLink] OF ST_McLink;
	nActiveLinkCount: UINT;
	/// 诊断（快任务写）：反馈丢失、仍作为障碍保留的动子数量（>0 应报警）
	nLostCount: UINT;
	/// 诊断：所有动子的最大跟随误差 um / 最大反馈间隔 s / 运行中见过的最大速度 um/s
	fTrackErrMaxAll: LREAL;
	fFbIntervalMaxAll: LREAL;
	fVelMaxSeen: LREAL;
	/// 诊断：fMargin 至少应为 fResTol + v_max*fResTolTime + 最大跟随误差 + v_max*fFbStaleTime
	fMarginNeeded: LREAL;
	/// stParam.fMargin 小于 fMarginNeeded：实际净空可能小于设定值，需加大 fMargin 或减小 fResTol
	bMarginLow: BOOL;
	/// 诊断：环形 road 能匀速跑的最高速度 um/s =（环长 - Σ最小中心距）/（车数 * 快周期），取所有环的最小值
	fRingFreeFlowVel: LREAL;
	/// 诊断：环形 road 过满（有动子规划速度超过 fRingFreeFlowVel），扰动后的走走停停波会一直绕环；锁存到 bResetDiag
	bRingPacked: BOOL;
END_VAR
VAR_GLOBAL CONSTANT
	/// 一个运动坐标系最多拼接的 road 数（跨路段指令的路径长度上限）
	cMaxSeg: UINT := 8;
	/// 拓扑表容量
	cMaxTopo: UINT := 32;
	/// 期望位置历史长度（周期），fLagTime/周期 不能超过它
	cMaxLag: UINT := 32;
	/// 滑动平均窗口最大值
	cMaxWin: UINT := 64;
	cMaxLink: UINT := 48;
	cBig: LREAL := 1.0E30;
	/// V2 错误码
	cErrNotReady: UDINT := 29673;
	cErrVelocityZero: UDINT := 29680;
	cErrParam: UDINT := 29701;
	cErrTarget: UDINT := 29702;
	cErrFrame: UDINT := 29703;
	cErrRoad: UDINT := 29704;
	cErrCoreNotRunning: UDINT := 29705;
	cErrAxisId: UDINT := 29708;
	/// 拓扑表中找不到从当前 road 到目标 road 的通路（或路径超过 cMaxSeg 段）
	cErrNoRoute: UDINT := 29709;
END_VAR

