// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FC_TopoAdd
// === DECLARATION ===
// 向全局拓扑表登记一条连接：road1 的某一端 接 road2 的某一端。初始化时调用（例如读完 JSON 后逐条调用）。
//   bRoad1End / bRoad2End：TRUE = 连接点在该 road 的末端(p = 长度)；FALSE = 在起点(p = 0)
// 例：road2 末端接 road1 起点，road1 末端接 road4 起点：
//   FC_TopoAdd(2, TRUE, 1, FALSE);  FC_TopoAdd(1, TRUE, 4, FALSE);
// 同一连接重复登记不会产生重复记录。返回 FALSE = 参数无效或表已满
FUNCTION FC_TopoAdd : BOOL
VAR_INPUT
	nRoad1: UINT;
	bRoad1End: BOOL;
	nRoad2: UINT;
	bRoad2End: BOOL;
END_VAR
VAR
	_k: UINT;
	_n: UINT;
END_VAR

// === IMPLEMENTATION ===
FC_TopoAdd := FALSE;
IF nRoad1 < 1 OR nRoad1 > GVL_MC.cRoadNum OR nRoad2 < 1 OR nRoad2 > GVL_MC.cRoadNum OR nRoad1 = nRoad2 THEN
	RETURN;
END_IF
_n := MIN(GVL_Motion.nTopoCount, GVL_Motion.cMaxTopo);
FOR _k := 1 TO _n DO
	IF (GVL_Motion.aTopo[_k].nRoad1 = nRoad1 AND GVL_Motion.aTopo[_k].bRoad1End = bRoad1End
	    AND GVL_Motion.aTopo[_k].nRoad2 = nRoad2 AND GVL_Motion.aTopo[_k].bRoad2End = bRoad2End)
	   OR (GVL_Motion.aTopo[_k].nRoad1 = nRoad2 AND GVL_Motion.aTopo[_k].bRoad1End = bRoad2End
	       AND GVL_Motion.aTopo[_k].nRoad2 = nRoad1 AND GVL_Motion.aTopo[_k].bRoad2End = bRoad1End) THEN
		FC_TopoAdd := TRUE;
		RETURN;
	END_IF
END_FOR
IF _n >= GVL_Motion.cMaxTopo THEN
	RETURN;
END_IF
// 先写完整条记录再增加计数：快任务只读 1..nTopoCount，不会读到半条
_n := _n + 1;
GVL_Motion.aTopo[_n].nRoad1 := nRoad1;
GVL_Motion.aTopo[_n].bRoad1End := bRoad1End;
GVL_Motion.aTopo[_n].nRoad2 := nRoad2;
GVL_Motion.aTopo[_n].bRoad2End := bRoad2End;
GVL_Motion.aTopo[_n].bActive := TRUE;
GVL_Motion.nTopoCount := _n;
FC_TopoAdd := TRUE;
