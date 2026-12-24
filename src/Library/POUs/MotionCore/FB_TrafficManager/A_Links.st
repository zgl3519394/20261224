// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_TrafficManager/A_Links
// === IMPLEMENTATION ===
// 生效的连接 = 全局拓扑表中已接通的连接 + 正在执行接驳指令的动子自带的连接（去重）。
// 拓扑表在前：静止在 road 端部的动子也能看到相邻 road 入口处的动子
_nLinks := 0;
FOR _q := 1 TO MIN(GVL_Motion.nTopoCount, GVL_Motion.cMaxTopo) DO
	IF GVL_Motion.aTopo[_q].bActive AND _nLinks < GVL_Motion.cMaxLink THEN
		_nLinks := _nLinks + 1;
		_aLink[_nLinks] := GVL_Motion.aTopo[_q];
	END_IF
END_FOR
FOR _q := 1 TO _n DO
	IF GVL_Motion.aExt[_q].stShared.bV2 AND GVL_Motion.aExt[_q].stShared.bEnabled AND GVL_Motion.aExt[_q].stShared.stLink.bActive THEN
		_bDup := FALSE;
		FOR _k := 1 TO _nLinks DO
			IF (_aLink[_k].nRoad1 = GVL_Motion.aExt[_q].stShared.stLink.nRoad1 AND _aLink[_k].nRoad2 = GVL_Motion.aExt[_q].stShared.stLink.nRoad2)
			   OR (_aLink[_k].nRoad1 = GVL_Motion.aExt[_q].stShared.stLink.nRoad2 AND _aLink[_k].nRoad2 = GVL_Motion.aExt[_q].stShared.stLink.nRoad1) THEN
				_bDup := TRUE;
			END_IF
		END_FOR
		IF NOT _bDup AND _nLinks < GVL_Motion.cMaxLink THEN
			_nLinks := _nLinks + 1;
			_aLink[_nLinks] := GVL_Motion.aExt[_q].stShared.stLink;
		END_IF
	END_IF
END_FOR
FOR _k := 1 TO GVL_Motion.cMaxLink DO
	IF _k <= _nLinks THEN
		GVL_Motion.aActiveLink[_k] := _aLink[_k];
	ELSE
		GVL_Motion.aActiveLink[_k].bActive := FALSE;
	END_IF
END_FOR
GVL_Motion.nActiveLinkCount := _nLinks;
