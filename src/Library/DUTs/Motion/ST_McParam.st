// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Motion/ST_McParam
// === DECLARATION ===
TYPE ST_McParam :
STRUCT
	/// 额外安全距离 um（叠加在 夹具半长+夹具半长+gap 之上）
	fMargin: LREAL := 0;
	/// 实际位置与期望位置偏差的基础容差 um，超过后逐步改用实际位置
	fResTol: LREAL := 10000;
	/// 随速度增加的容差 s（容差 += |v| * fResTolTime），吸收延迟参数误差
	fResTolTime: LREAL := 0.02;
	/// 输出设定值到"测得实际位置"的总延迟 s —— 现场需用 stStatus.fLagEstimate 测量后设定
	fLagTime: LREAL := 0.044;
	/// 故障权重释放速率 1/s
	fFaultRelease: LREAL := 2.0;
	/// alpha-beta 观测器增益 alpha（beta 自动取 alpha^2/(2-alpha)）
	fObsAlpha: LREAL := 0.5;
	/// 硬阻挡保护预留系数 0..1：间距额外预留 系数*(急停距离 + v*fReactTime)
	fReserveRatio: LREAL := 0.0;
	fReactTime: LREAL := 0.02;
	/// 屏障突变时允许的最大减速度倍数（<=0 时取 GVL_MC.nMaxDecRatio）
	fEmgRatio: LREAL := 0.0;
	/// 是否用 road 端点限制动子中心（速度/点动模式在直线上会停在端点）
	bLimitRoadEnds: BOOL := FALSE;
	fRoadEndMargin: LREAL := 0;
	/// 外部改写 stNcTOPLC.fActPos（SetPosition/Home）检测阈值 um
	fExtSetEps: LREAL := 1.0;
	/// 速度过小视为静止 um/s（用于诊断）
	fLagEstMinVel: LREAL := 50000;
	/// 反馈丢失（nRoadID 无效）宽限时间 s：宽限内按其规划推算位置（相信驱动器仍在跟随设定值），
	/// 到期后按推算位置 + 急停距离（最早可能停止点）作为障碍。用 stStatus.fLostTimeMax（短暂丢失的最长时间）整定。
	/// 若反馈丢失可能意味着驱动器已自行停车，设 0 并配合 fReserveRatio（否则最小间距下后车来不及停）
	fLostGraceTime: LREAL := 0.05;
	/// 反馈丢失超过宽限时间后，丢失的动子自身按指令减速度停下，恢复前不再起动
	bStopLostMover: BOOL := TRUE;
	/// 重复反馈桥接时间 s：实际位置值未变化且未超过该时间时只预测不校正；0 = 关闭（每周期都当新采样）
	/// 设为 实测反馈周期(GVL_Motion.fFbIntervalMaxAll) + 半个快周期
	fFbStaleTime: LREAL := 0.0;
	/// 跟随误差上限 um：|期望实际位置 - 观测实际位置| 超过它时插补器按急停减速度停下并中止当前指令；0 = 关闭。
	/// 防止被卡住的动子规划继续前进（环形上领先超过半圈后邻居会按错误位置推进）。
	/// 取 3 倍以上实测 GVL_Motion.fTrackErrMaxAll，且小于最短环长的 1/4
	fTrackErrLimit: LREAL := 50000;
END_STRUCT
END_TYPE

