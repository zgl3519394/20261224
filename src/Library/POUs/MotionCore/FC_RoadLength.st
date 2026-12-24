// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FC_RoadLength
// === DECLARATION ===
// road 长度：优先 GVL_MC.aRoadRef（FTS_AxisGroupList.M_Init 加载），否则取轴参数里的 aRoad
FUNCTION FC_RoadLength : LREAL
VAR_IN_OUT
	stAxis: ST_Axis;
END_VAR
VAR_INPUT
	nRoadId: UINT;
END_VAR

// === IMPLEMENTATION ===
FC_RoadLength := 0;
IF nRoadId < 1 OR nRoadId > GVL_MC.cRoadNum THEN
	RETURN;
END_IF
IF GVL_MC.aRoadRef[nRoadId].fLength > 0 THEN
	FC_RoadLength := GVL_MC.aRoadRef[nRoadId].fLength;
ELSIF stAxis.stAxisParam.stRoadParam.aRoad[nRoadId].fLength > 0 THEN
	FC_RoadLength := stAxis.stAxisParam.stRoadParam.aRoad[nRoadId].fLength;
END_IF
