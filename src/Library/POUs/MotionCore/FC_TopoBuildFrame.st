// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FC_TopoBuildFrame
// === DECLARATION ===
// 拓扑寻路 + 建立运动坐标系：在全局拓扑表（只用已接通的连接）上找出 nFrom -> nTo 段数最少的路径，
// 并把路径上的 road 依次拼成一个坐标系（nFrom 为第一段：s = p）。
// 搜索状态 = (road, 驶出端)：经过一条 road 必须一端进、另一端出，这样拼出来的才是一条一维路径。
// 返回 0 = 成功；cErrRoad = road 号/长度无效；cErrNoRoute = 无通路或超过 cMaxSeg 段；cErrFrame = 拼接失败
FUNCTION FC_TopoBuildFrame : UDINT
VAR_IN_OUT
	stAxis: ST_Axis;
	stFrame: ST_McFrame;
END_VAR
VAR_INPUT
	nFrom: UINT;
	nTo: UINT;
END_VAR
VAR
	/// 状态号 = (road - 1) * 2 + (1 = 从末端驶出, 0 = 从起点驶出)；深度 0 = 未访问
	_aDepth: ARRAY[0..2 * GVL_MC.cRoadNum - 1] OF UINT;
	_aPrev: ARRAY[0..2 * GVL_MC.cRoadNum - 1] OF UINT;
	_aQueue: ARRAY[0..2 * GVL_MC.cRoadNum - 1] OF UINT;
	_aPath: ARRAY[1..GVL_Motion.cMaxSeg] OF UINT;
	_nHead: UINT;
	_nTail: UINT;
	_nTopo: UINT;
	_s: UINT;
	_s2: UINT;
	_sP: UINT;
	_sFound: UINT;
	_r: UINT;
	_r2: UINT;
	_bEnd: BOOL;
	_bIn: BOOL;
	_k: UINT;
	_d: INT;
	_nLen: INT;
	_nBefore: UINT;
	_fL: LREAL;
	_stF: ST_McFrame;
END_VAR
VAR CONSTANT
	cNone: UINT := 65535;
END_VAR

// === IMPLEMENTATION ===
FC_TopoBuildFrame := GVL_Motion.cErrRoad;
IF nFrom < 1 OR nFrom > GVL_MC.cRoadNum OR nTo < 1 OR nTo > GVL_MC.cRoadNum OR nFrom = nTo THEN
	RETURN;
END_IF
_nTopo := MIN(GVL_Motion.nTopoCount, GVL_Motion.cMaxTopo);

// 广度优先搜索：起点 road 两端都可以驶出
_nHead := 0;
_nTail := 0;
FOR _k := 0 TO 1 DO
	_s := (nFrom - 1) * 2 + _k;
	_aDepth[_s] := 1;
	_aPrev[_s] := cNone;
	_aQueue[_nTail] := _s;
	_nTail := _nTail + 1;
END_FOR
_sFound := cNone;
WHILE _nHead < _nTail AND _sFound = cNone DO
	_s := _aQueue[_nHead];
	_nHead := _nHead + 1;
	_r := _s / 2 + 1;
	_bEnd := (_s MOD 2) = 1;
	IF _aDepth[_s] < GVL_Motion.cMaxSeg THEN
		FOR _k := 1 TO _nTopo DO
			IF GVL_Motion.aTopo[_k].bActive AND _sFound = cNone THEN
				_r2 := 0;
				IF GVL_Motion.aTopo[_k].nRoad1 = _r AND GVL_Motion.aTopo[_k].bRoad1End = _bEnd THEN
					_r2 := GVL_Motion.aTopo[_k].nRoad2;
					_bIn := GVL_Motion.aTopo[_k].bRoad2End;
				ELSIF GVL_Motion.aTopo[_k].nRoad2 = _r AND GVL_Motion.aTopo[_k].bRoad2End = _bEnd THEN
					_r2 := GVL_Motion.aTopo[_k].nRoad1;
					_bIn := GVL_Motion.aTopo[_k].bRoad1End;
				END_IF
				IF _r2 >= 1 AND _r2 <= GVL_MC.cRoadNum AND _r2 <> _r AND _r2 <> nFrom THEN
					// 从 _bIn 端驶入 -> 从另一端驶出
					_s2 := (_r2 - 1) * 2;
					IF NOT _bIn THEN
						_s2 := _s2 + 1;
					END_IF
					IF _aDepth[_s2] = 0 THEN
						_aDepth[_s2] := _aDepth[_s] + 1;
						_aPrev[_s2] := _s;
						_aQueue[_nTail] := _s2;
						_nTail := _nTail + 1;
						IF _r2 = nTo THEN
							_sFound := _s2;
						END_IF
					END_IF
				END_IF
			END_IF
		END_FOR
	END_IF
END_WHILE
IF _sFound = cNone THEN
	FC_TopoBuildFrame := GVL_Motion.cErrNoRoute;
	RETURN;
END_IF

// 回溯得到路径（状态序列），再从起点开始逐段拼接
_nLen := UINT_TO_INT(_aDepth[_sFound]);
_s := _sFound;
FOR _d := _nLen TO 1 BY -1 DO
	_aPath[_d] := _s;
	_s := _aPrev[_s];
END_FOR
_fL := FC_RoadLength(stAxis := stAxis, nRoadId := nFrom);
IF _fL <= 0 THEN
	RETURN;
END_IF
_stF := FC_FrameInit(nRoadId := nFrom, fLength := _fL, bCyclic := FALSE);
FOR _d := 2 TO _nLen DO
	_sP := _aPath[_d - 1];
	_s := _aPath[_d];
	_r := _sP / 2 + 1;
	_r2 := _s / 2 + 1;
	_fL := FC_RoadLength(stAxis := stAxis, nRoadId := _r2);
	IF _fL <= 0 THEN
		RETURN;
	END_IF
	_nBefore := _stF.nSegCount;
	// 上一段从它的驶出端接出；新段的驶入端 = 驶出端的另一端
	IF NOT FC_FrameAttach(stFrame := _stF, nAtRoad := _r, bAtRoadEnd := ((_sP MOD 2) = 1),
	                      nNewRoad := _r2, fNewLength := _fL, bNewRoadEnd := ((_s MOD 2) = 0))
	   OR _stF.nSegCount <> _nBefore + 1 THEN
		FC_TopoBuildFrame := GVL_Motion.cErrFrame;
		RETURN;
	END_IF
END_FOR
stFrame := _stF;
FC_TopoBuildFrame := 0;
