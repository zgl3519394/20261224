// PATH: _root/Device/Plc Logic/Application/Library/GVLs/GVL_MotionRt
// === DECLARATION ===
VAR_GLOBAL
	/// 交通管理器（单实例）。每个快周期由第一个被调用的 FTS_NCGenerator 触发一次
	fbManager: FB_TrafficManager;
END_VAR

