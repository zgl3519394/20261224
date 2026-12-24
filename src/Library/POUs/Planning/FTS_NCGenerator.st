// PATH: _root/Device/Plc Logic/Application/Library/POUs/Planning/FTS_NCGenerator
// === DECLARATION ===
// 插补器。名称、引脚与调用方式和原版相同（每个动子一个实例，快任务里逐轴调用），内部换成新运动核：
//  - 规划、插补在路径坐标中进行（坐标解耦），每周期在线生成设定值（FB_OnlineGenerator）
//  - 防碰撞屏障由交通管理器按实际位置给出（GVL_MotionRt.fbManager）
//    每个快周期第一个被调用的实例先运行一次交通管理器，上层程序不需要增加任何调用
//  - 轴按轴号 stNcTOPLC.nAxisId 登记（1..GVL_MC.MAX_MOVER），不要求等于调用方数组下标
// 注意：所有实例的 nWindowSize 必须相同；fCycleTime 必须是实际调用周期
FUNCTION_BLOCK FTS_NCGenerator
VAR_IN_OUT
	stAxis: ST_Axis;
END_VAR
VAR_INPUT
	///滤波窗口大小
	nWindowSize: UINT;
	fCycleTime: LREAL;
END_VAR
VAR
	_fbGen: FB_OnlineGenerator;
	_nId: UINT;
	/// 本实例最近一次运行时的 GVL_Motion.nCoreCycle
	_nMyCycle: UDINT;
	_pMe: POINTER TO ST_Axis;
END_VAR

// === IMPLEMENTATION ===
IF fCycleTime <= 0 THEN
	RETURN;
END_IF

// 本实例在当前运动核周期里已经运行过 -> 新的快周期开始：先运行交通管理器（使用上一周期各轴发布的数据和反馈）
IF _nMyCycle = GVL_Motion.nCoreCycle THEN
	GVL_Motion.fCoreCycleTime := fCycleTime;
	GVL_MotionRt.fbManager(fCycleTime := fCycleTime, nWindowSize := nWindowSize,
	                      bClearLost := GVL_Motion.bClearLost, nClearLostId := GVL_Motion.nClearLostId, bResetDiag := GVL_Motion.bResetDiag);
	GVL_Motion.nCoreCycle := GVL_Motion.nCoreCycle + 1;
END_IF
_nMyCycle := GVL_Motion.nCoreCycle;

// 按轴号登记
IF stAxis.stNcTOPLC.nAxisId < 1 OR stAxis.stNcTOPLC.nAxisId > GVL_MC.MAX_MOVER THEN
	RETURN;
END_IF
_nId := DWORD_TO_UINT(stAxis.stNcTOPLC.nAxisId);
_pMe := ADR(stAxis);
IF GVL_Motion.apAxis[_nId] <> _pMe THEN
	IF GVL_Motion.apAxis[_nId] <> 0 AND GVL_Motion.aExt[_nId].stShared.nGenCycle = GVL_Motion.nCoreCycle THEN
		// 本周期已有另一个 ST_Axis 用了同一个轴号：不处理，计数报警
		GVL_Motion.nIdConflict := GVL_Motion.nIdConflict + 1;
		RETURN;
	END_IF
	GVL_Motion.apAxis[_nId] := _pMe;
END_IF
IF _nId > GVL_Motion.nMaxId THEN
	GVL_Motion.nMaxId := _nId;
END_IF

_fbGen(stAxis := stAxis, stExt := GVL_Motion.aExt[_nId], fCycleTime := fCycleTime, nWindowSize := GVL_Motion.nWinActive);
