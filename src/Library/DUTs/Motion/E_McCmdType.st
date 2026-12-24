// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Motion/E_McCmdType
// === DECLARATION ===
{attribute 'qualified_only' := ''}
{attribute 'strict' := ''}
TYPE E_McCmdType :
(
	MCMD_NONE := 0,
	/// 位置指令（绝对/相对/取模/摆渡）
	MCMD_POSITION := 1,
	/// 速度指令（MoveVelocity / Jog）
	MCMD_VELOCITY := 2,
	/// Halt：按给定减速度停下
	MCMD_HALT := 3,
	/// Stop：按给定减速度停下（轴进入 Stopping，由慢任务 FB 管理 bStopping）
	MCMD_STOP := 4
);
END_TYPE

