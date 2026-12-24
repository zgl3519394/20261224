// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_OnlineGenerator/A_Latch
// === IMPLEMENTATION ===
// 序列锁读取指令邮箱：nSeqEnd = nSeqBegin 且拷贝前后未变化才接受
_nEnd := stExt.stCmd.nSeqEnd;
IF _nEnd <> _nLatchedSeq AND _nEnd = stExt.stCmd.nSeqBegin THEN
	_stTmp := stExt.stCmd.stData;
	IF stExt.stCmd.nSeqBegin = _nEnd AND stExt.stCmd.nSeqEnd = _nEnd THEN
		_nLatchedSeq := _nEnd;
		stExt.stStatus.nLatchedSeq := _nEnd;
		_nErr := M_Accept(stC := _stTmp);
		IF _nErr <> 0 THEN
			stExt.stStatus.nErrorId := _nErr;
			stExt.stStatus.nErrorSeq := _nEnd;
			// 被拒绝：若正在运动，按当前减速度停下
			_stCmd.eType := E_McCmdType.MCMD_HALT;
			_stCmd.stLink.bActive := FALSE;
			_fVmax := 0;
			_bCmdActive := (_fV <> 0);
		END_IF
	END_IF
END_IF
