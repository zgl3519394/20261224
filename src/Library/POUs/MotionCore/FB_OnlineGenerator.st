// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_OnlineGenerator
// === DECLARATION ===
// V2 在线插补器（每个动子一个实例，快任务调用，由同名引脚的 FTS_NCGenerator 包装调用）
//  - 规划与插补只在路径坐标 s 中进行，road 本地坐标只在输入/输出边界换算
//  - 每周期在线生成：速度 = min(指令速度, 到目标的离散制动曲线, 到屏障的离散制动曲线)，受加/减速度限制
//  - 屏障由 FB_TrafficManager 根据前后动子的规划停止点与实际位置给出
//  - 输出经滑动平均(nWindowSize 周期)得到有限加加速度的设定值
//  - 定位指令 fJerk > 0 时改用在线 7 段 S 型（M_PlanS）：每周期选可行的最大加加速度，
//    速度、加速度、加加速度受限，停止距离按 FC_StopDistS；fJerk = 0 时保持原 T 型（M_PlanT）
FUNCTION_BLOCK FB_OnlineGenerator
VAR_IN_OUT
	stAxis: ST_Axis;
	stExt: ST_McAxisExt;
END_VAR
VAR_INPUT
	/// 本任务周期 s
	fCycleTime: LREAL;
	/// 滑动平均窗口（周期数），仅在静止时生效
	nWindowSize: UINT;
END_VAR
VAR
	_bInit: BOOL;
	_stFrame: ST_McFrame;
	_stCmd: ST_McCmdData;
	_stTmp: ST_McCmdData;
	_bCmdActive: BOOL;
	_nLatchedSeq: UDINT;
	/// 原始规划状态（路径坐标）
	_fS: LREAL;
	_fV: LREAL;
	_fVLast: LREAL;
	/// 原始规划加速度（路径坐标）：S 型时为规划状态，T 型时为相邻两周期速度差
	_fA: LREAL;
	_fTargetS: LREAL;
	_fVmax: LREAL;
	_fAcc: LREAL;
	_fDec: LREAL;
	_fDecEmgRatio: LREAL;
	/// 当前定位指令的加加速度，0 = T 型
	_fJerk: LREAL;
	/// 本周期按 S 型规划
	_bSAct: BOOL;
	/// S 型落地阶段（锁存，新指令复位）
	_bLand: BOOL;
	_nVelDirS: INT := 1;
	_fGap: LREAL;
	_bEmg: BOOL;
	_bLimited: BOOL;
	_bInVel: BOOL;
	_bHoldOneCycle: BOOL;
	_nConstVel: UDINT;
	/// 滑动平均
	_aBuf: ARRAY[0..GVL_Motion.cMaxWin - 1] OF LREAL;
	_nBufIdx: UINT;
	_nWin: UINT := 1;
	_fBufSum: LREAL;
	_nSettle: UDINT;
	_nResum: UDINT;
	_fSLastFilt: LREAL;
	_fOutS: LREAL;
	_fOutSPrev: LREAL;
	_fOutV: LREAL;
	_fOutVPrev: LREAL;
	_fOutA: LREAL;
	/// road 本地输出
	_nOutRoad: UINT;
	_fOutPos: LREAL;
	_fOutSign: LREAL := 1;
	_nRawRoad: UINT;
	_fRawPos: LREAL;
	_fRawSign: LREAL := 1;
	_fLastWrittenPos: LREAL;
	_nLastWrittenRoad: UINT;
	_fRingTurns: LREAL;
	_nMoveCounter: UDINT;
	_bMoving: BOOL;
	_dt: LREAL;
	// 临时
	_nSig: INT;
	_nHint: INT;
	_fU: LREAL;
	_fUn: LREAL;
	_fUCmd: LREAL;
	_fUB: LREAL;
	_fDB: LREAL;
	_fFront: LREAL;
	_fTolSelf: LREAL;
	_fDecUse: LREAL;
	_fLen: LREAL;
	_nRoad: UINT;
	_nWinReq: UINT;
	_i: UINT;
	_nErr: UDINT;
	_nEnd: UDINT;
	_nTgtRoad: UINT;
	_fTgtPos: LREAL;
	_fSegSignTmp: LREAL;
	_fDS: LREAL;
	_bNewFrame: BOOL;
END_VAR
VAR CONSTANT
	cEps: LREAL := 1.0E-6;
END_VAR

// === IMPLEMENTATION ===
IF fCycleTime <= 0 THEN
	RETURN;
END_IF
_dt := fCycleTime;
IF GVL_Motion.stParam.fEmgRatio > 0 THEN
	_fDecEmgRatio := MAX(1.0, GVL_Motion.stParam.fEmgRatio);
ELSE
	_fDecEmgRatio := MAX(1.0, UINT_TO_LREAL(GVL_MC.nMaxDecRatio));
END_IF

A_Sync();
IF stAxis.stAxisStatus.bEnabled AND _bInit THEN
	A_Latch();
	A_Plan();
END_IF
A_Filter();
A_Output();
A_Publish();
