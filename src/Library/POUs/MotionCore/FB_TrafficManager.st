// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_TrafficManager
// === DECLARATION ===
// V2 交通管理器（单实例 GVL_MotionRt.fbManager，快任务；每周期由第一个被调用的 FTS_NCGenerator 触发一次，先于所有插补）
//  各轴通过 GVL_Motion.apAxis[轴号] 访问（FTS_NCGenerator 每次调用时登记），所有下标都是轴号 nAxisId
//  1. 对每个动子的实际位置 stCodToNCParam.fActualPos 做 alpha-beta 观测（位置/速度）
//     - 重复的旧反馈值（未超过 stParam.fFbStaleTime）只预测不校正
//     - 反馈丢失（nRoadID 无效）的动子继续作为障碍（不从列表删除）：
//       宽限 stParam.fLostGraceTime 内按其自身规划推算位置（邻居也按其规划处理），
//       到期时投影到最早可能的停止点（推算状态 + 急停距离）并冻结；
//       只有重新出现或 bClearLost 上升沿（人工确认已移走）才解除
//  2. 按实际位置维护每条 road 上的有序列表（取代 V1 的前后置链表，单写者=快任务）
//  3. 对每个 V2 动子，在其路径坐标（含生效的接驳连接）中找前/后最近的动子，计算屏障：
//       规划停止点 S_plan（平滑、无手风琴）
//       实际停止点 S_act（实际位置 + 实际速度）
//       残差 r = 期望实际位置(输出延迟 fLagTime) - 观测实际位置；r 超容差时逐步以 S_act 为准
//     屏障 = G - (夹具半长 + 夹具半长 + gap + margin [+ 硬阻挡预留])
//  4. 跟随误差超过 stParam.fTrackErrLimit 时置 stStatus.bTrackFault，插补器急停并中止指令（规划不得远离卡住的动子）
//  5. 诊断：跟随误差、反馈间隔、丢失时间，fMargin 是否覆盖残差容差（GVL_Motion.bMarginLow），
//     环形 road 是否过满（GVL_Motion.fRingFreeFlowVel / bRingPacked）
FUNCTION_BLOCK FB_TrafficManager
VAR_INPUT
	fCycleTime: LREAL;
	/// 滑动平均窗口请求值（所有动子统一；只在全部使能动子静止时生效，见 GVL_Motion.nWinActive / bWindowPending）
	nWindowSize: UINT;
	/// 上升沿：人工确认反馈丢失的动子已不在轨道上，清除其占用
	bClearLost: BOOL;
	/// 要清除的轴号；0 = 清除所有丢失的动子
	nClearLostId: UINT;
	/// 上升沿：清除诊断最大值
	bResetDiag: BOOL;
END_VAR
VAR_OUTPUT
	/// 当前反馈丢失、仍作为障碍保留的动子数量
	nLostCount: UINT;
END_VAR
VAR
	/// 本周期有有效实际位置
	_aPresent: ARRAY[1..GVL_MC.MAX_MOVER] OF BOOL;
	/// 在列表中（有效 或 反馈丢失但保留）
	_aTracked: ARRAY[1..GVL_MC.MAX_MOVER] OF BOOL;
	_aObsInit: ARRAY[1..GVL_MC.MAX_MOVER] OF BOOL;
	_aObsRoad: ARRAY[1..GVL_MC.MAX_MOVER] OF UINT;
	/// 观测实际位置（road 本地；环形取模）；反馈丢失时冻结为最后可信值
	_aObsX: ARRAY[1..GVL_MC.MAX_MOVER] OF LREAL;
	/// 观测实际速度（road 本地方向）
	_aObsV: ARRAY[1..GVL_MC.MAX_MOVER] OF LREAL;
	/// 反馈丢失
	_aLost: ARRAY[1..GVL_MC.MAX_MOVER] OF BOOL;
	_aLostTime: ARRAY[1..GVL_MC.MAX_MOVER] OF LREAL;
	/// 反馈丢失且宽限已到期：位置已投影到最早可能停止点并冻结
	_aLostProj: ARRAY[1..GVL_MC.MAX_MOVER] OF BOOL;
	/// 上次收到的原始实际位置值
	_aLastRaw: ARRAY[1..GVL_MC.MAX_MOVER] OF LREAL;
	/// 距上次被观测器接受为新采样的时间 s
	_aFbAge: ARRAY[1..GVL_MC.MAX_MOVER] OF LREAL;
	/// 距上次数值变化的时间 s
	_aChgAge: ARRAY[1..GVL_MC.MAX_MOVER] OF LREAL;
	/// 故障权重 [动子, 0=作为前车/1=作为后车]
	_aW: ARRAY[1..GVL_MC.MAX_MOVER, 0..1] OF LREAL;
	_aWNew: ARRAY[1..GVL_MC.MAX_MOVER, 0..1] OF LREAL;
	_aList: ARRAY[1..GVL_MC.cRoadNum, 1..GVL_MC.MAX_MOVER] OF UINT;
	_aCount: ARRAY[1..GVL_MC.cRoadNum] OF UINT;
	_aRank: ARRAY[1..GVL_MC.MAX_MOVER] OF UINT;
	_aListRoad: ARRAY[1..GVL_MC.MAX_MOVER] OF UINT;
	_aLagF: ARRAY[1..GVL_MC.MAX_MOVER] OF LREAL;
	_aLink: ARRAY[1..GVL_Motion.cMaxLink] OF ST_McLink;
	_nLinks: UINT;
	_dt: LREAL;
	_n: UINT;
	_fAlpha: LREAL;
	_fBeta: LREAL;
	_fEmgRatio: LREAL;
	_fbClearTrig: R_TRIG;
	_fbDiagTrig: R_TRIG;
	_bClear: BOOL;
	_bDiagReset: BOOL;
	_fVelMax: LREAL;
	// 当前处理的动子 / 邻居（动作间传参）
	_i: UINT;
	_j: UINT;
	_fSig: LREAL;
	_stNF: ST_McFrame;
	_fActSi: LREAL;
	_fSJ: LREAL;
	_fG: LREAL;
	_bFault: BOOL;
	_refSh: REFERENCE TO ST_McShared;
	_refSt: REFERENCE TO ST_McStatus;
	_refShJ: REFERENCE TO ST_McShared;
	// 临时
	_r: UINT;
	_k: UINT;
	_m: UINT;
	_q: UINT;
	_nR: UINT;
	_nR2: UINT;
	_nK: UINT;
	_nRk: UINT;
	_nCnt: UINT;
	_kSeg: UINT;
	_kNext: UINT;
	_kJ: UINT;
	_nIter: UINT;
	_nSide: UINT;
	_nSideIdx: UINT;
	_nLag: UINT;
	_nIdx: UINT;
	_nPass: UINT;
	_bCyc: BOOL;
	_bDup: BOOL;
	_bJV2: BOOL;
	_bJLost: BOOL;
	_bJConf: BOOL;
	_bChg: BOOL;
	_bNew: BOOL;
	_fLen: LREAL;
	_fRaw: LREAL;
	_fMeas: LREAL;
	_fXp: LREAL;
	_fRes: LREAL;
	_fTau: LREAL;
	_fVKeep: LREAL;
	_fKey: LREAL;
	_fD: LREAL;
	_fDirP: LREAL;
	_fBound: LREAL;
	_fB: LREAL;
	_fDist: LREAL;
	_fHalfI: LREAL;
	_fHalfJ: LREAL;
	_fVi: LREAL;
	_fPhysGap: LREAL;
	_fSegJ: LREAL;
	_fVJact: LREAL;
	_fSJraw: LREAL;
	_fVJraw: LREAL;
	/// 邻居原始规划加速度（本坐标系）与 S 型加加速度（0 = T 型）
	_fAJraw: LREAL;
	_fJerkJ: LREAL;
	_fDirJ: LREAL;
	_fDecJ: LREAL;
	_fDecI: LREAL;
	_fDP: LREAL;
	_fDA: LREAL;
	_fSPlan: LREAL;
	_fSAct: LREAL;
	_fSExp: LREAL;
	_fTol: LREAL;
	_fW: LREAL;
	_fWf: LREAL;
	_fTmp: LREAL;
	_fLagNow: LREAL;
	_fRel: LREAL;
	_fS0: LREAL;
	_fV0: LREAL;
	_fStop: LREAL;
	_fTrkMax: LREAL;
	_fFbIntMax: LREAL;
	_k1: UINT;
	_k2: UINT;
	_nIdx0: UINT;
	_fDecL: LREAL;
	_bTF: BOOL;
	/// 实际位置不在规划路径上的持续时间
	_aOffTime: ARRAY[1..GVL_MC.MAX_MOVER] OF LREAL;
	_bOff: BOOL;
	_fJoint: LREAL;
	_bAdj: BOOL;
	_bConn: BOOL;
	_bKnown: BOOL;
	_fSumD: LREAL;
	_fVRing: LREAL;
	_fRingVff: LREAL;
	/// 满环诊断（锁存到 bResetDiag）
	_bRingPacked: BOOL;
	_bWinInit: BOOL;
	_bAllStill: BOOL;
END_VAR

// === IMPLEMENTATION ===
IF fCycleTime <= 0 THEN
	RETURN;
END_IF
_dt := fCycleTime;
_n := MIN(GVL_Motion.nMaxId, GVL_MC.MAX_MOVER);
_fAlpha := LIMIT(0.05, GVL_Motion.stParam.fObsAlpha, 1.0);
_fBeta := _fAlpha * _fAlpha / (2.0 - _fAlpha);
IF GVL_Motion.stParam.fEmgRatio > 0 THEN
	_fEmgRatio := MAX(1.0, GVL_Motion.stParam.fEmgRatio);
ELSE
	_fEmgRatio := MAX(1.0, UINT_TO_LREAL(GVL_MC.nMaxDecRatio));
END_IF
_nLag := LREAL_TO_UINT(MAX(0.0, GVL_Motion.stParam.fLagTime) / _dt);
IF _nLag > GVL_Motion.cMaxLag - 1 THEN
	_nLag := GVL_Motion.cMaxLag - 1;
END_IF
_fbClearTrig(CLK := bClearLost);
_fbDiagTrig(CLK := bResetDiag);
_bClear := _fbClearTrig.Q;
_bDiagReset := _fbDiagTrig.Q;

// 上一周期没有被 FTS_NCGenerator 调用的轴：不再当作 V2 动子（其反馈也不再更新，A_Observe 中清除跟踪）
FOR _q := 1 TO _n DO
	IF GVL_Motion.aExt[_q].stShared.nGenCycle <> GVL_Motion.nCoreCycle THEN
		GVL_Motion.aExt[_q].stShared.bV2 := FALSE;
		GVL_Motion.aExt[_q].stShared.bEnabled := FALSE;
	END_IF
END_FOR

// 滑动平均窗口：所有动子必须相同。修改只在全部使能动子静止时统一生效
IF NOT _bWinInit THEN
	GVL_Motion.nWinActive := nWindowSize;
	_bWinInit := TRUE;
END_IF
IF nWindowSize <> GVL_Motion.nWinActive THEN
	_bAllStill := TRUE;
	FOR _q := 1 TO _n DO
		IF GVL_Motion.aExt[_q].stShared.bV2 AND GVL_Motion.aExt[_q].stShared.bEnabled AND NOT GVL_Motion.aExt[_q].stStatus.bStandstill THEN
			_bAllStill := FALSE;
		END_IF
	END_FOR
	IF _bAllStill THEN
		GVL_Motion.nWinActive := nWindowSize;
	END_IF
END_IF
GVL_Motion.bWindowPending := nWindowSize <> GVL_Motion.nWinActive;

A_Observe();
A_Lists();
A_Links();
FOR _i := 1 TO _n DO
	A_Subject();
END_FOR
A_FaultRelease();
A_Diag();
