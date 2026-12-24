// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_McCmdHandle
// === DECLARATION ===
// 慢任务指令通道：写指令邮箱（序列锁），并根据快任务状态给出 Active/Done/Aborted/Error
FUNCTION_BLOCK FB_McCmdHandle
VAR_OUTPUT
	nSeq: UDINT;
	bIssued: BOOL;
	bActive: BOOL;
	bDone: BOOL;
	bAborted: BOOL;
	bError: BOOL;
	nErrorId: UDINT;
	bInVelocity: BOOL;
END_VAR
VAR
	_nId: UINT;
	_nLastCore: UDINT;
	_nCoreStale: UINT;
	/// 下发后等待快任务锁存的慢周期数
	_nWaitLatch: UINT;
END_VAR
VAR CONSTANT
	/// 超过该慢周期数仍未被锁存 -> 报错（该轴的 FTS_NCGenerator 没有被调用）
	cMaxWaitLatch: UINT := 50;
END_VAR

// === IMPLEMENTATION ===
;
