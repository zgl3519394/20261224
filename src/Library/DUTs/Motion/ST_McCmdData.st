// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Motion/ST_McCmdData
// === DECLARATION ===
/// 指令内容（慢任务写，快任务锁存）
TYPE ST_McCmdData :
STRUCT
	eType: E_McCmdType;
	/// 位置指令：fDistance 为相对量（叠加在当前目标上，Additive 语义）
	bRelative: BOOL;
	/// 位置指令：环形取模目标，方向由 nDirection 决定
	bModulo: BOOL;
	/// +1 / -1，road 本地方向（速度指令、取模指令）
	nDirection: INT;
	/// 目标 road（0 = 当前 road）
	nTargetRoad: UINT;
	/// 目标位置，road 本地坐标 um
	fTargetPos: LREAL;
	fDistance: LREAL;
	fVelocity: LREAL;
	fAcc: LREAL;
	fDec: LREAL;
	fJerk: LREAL;
	/// 本体间隙 um（0 = stAxisParam.fGap）
	fGap: LREAL;
	/// 不做防碰撞（对应 bCollsionNotValid）
	bNoCollision: BOOL;
	stLink: ST_McLink;
END_STRUCT
END_TYPE

