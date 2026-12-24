// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FC_TopoSetConnected
// === DECLARATION ===
// 设置 road1 与 road2 之间的连接当前是否接通（摆渡 road 按对接信号调用，可每周期调用）。
// 未接通的连接：寻路不经过它，防碰撞也不把对面 road 上的动子当作邻居。
// 返回 FALSE = 拓扑表中没有这两条 road 的连接
FUNCTION FC_TopoSetConnected : BOOL
VAR_INPUT
	nRoad1: UINT;
	nRoad2: UINT;
	bConnected: BOOL;
END_VAR
VAR
	_k: UINT;
END_VAR

// === IMPLEMENTATION ===
FC_TopoSetConnected := FALSE;
FOR _k := 1 TO MIN(GVL_Motion.nTopoCount, GVL_Motion.cMaxTopo) DO
	IF (GVL_Motion.aTopo[_k].nRoad1 = nRoad1 AND GVL_Motion.aTopo[_k].nRoad2 = nRoad2)
	   OR (GVL_Motion.aTopo[_k].nRoad1 = nRoad2 AND GVL_Motion.aTopo[_k].nRoad2 = nRoad1) THEN
		GVL_Motion.aTopo[_k].bActive := bConnected;
		FC_TopoSetConnected := TRUE;
	END_IF
END_FOR
