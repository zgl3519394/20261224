// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_TrafficManager/A_Lists
// === IMPLEMENTATION ===
// 1) 保留仍在原 road 上的动子（含反馈丢失但保留的；沿用上周期顺序，近乎有序 -> 插入排序 O(n)）
FOR _r := 1 TO GVL_MC.cRoadNum DO
	_m := 0;
	FOR _k := 1 TO _aCount[_r] DO
		_q := _aList[_r, _k];
		IF _q >= 1 AND _q <= _n THEN
			IF _aTracked[_q] AND _aObsRoad[_q] = _r THEN
				_m := _m + 1;
				_aList[_r, _m] := _q;
			END_IF
		END_IF
	END_FOR
	_aCount[_r] := _m;
END_FOR
// 2) 新加入的动子
FOR _q := 1 TO _n DO
	_aListRoad[_q] := 0;
END_FOR
FOR _r := 1 TO GVL_MC.cRoadNum DO
	FOR _k := 1 TO _aCount[_r] DO
		_aListRoad[_aList[_r, _k]] := _r;
	END_FOR
END_FOR
FOR _q := 1 TO _n DO
	IF _aTracked[_q] AND _aListRoad[_q] <> _aObsRoad[_q] THEN
		_r := _aObsRoad[_q];
		IF _aCount[_r] < GVL_MC.MAX_MOVER THEN
			_aCount[_r] := _aCount[_r] + 1;
			_aList[_r, _aCount[_r]] := _q;
		END_IF
	END_IF
END_FOR
// 3) 按观测实际位置插入排序，更新名次
FOR _r := 1 TO GVL_MC.cRoadNum DO
	FOR _k := 2 TO _aCount[_r] DO
		_q := _aList[_r, _k];
		_fKey := _aObsX[_q];
		_m := _k;
		WHILE _m > 1 AND_THEN _aObsX[_aList[_r, _m - 1]] > _fKey DO
			_aList[_r, _m] := _aList[_r, _m - 1];
			_m := _m - 1;
		END_WHILE
		_aList[_r, _m] := _q;
	END_FOR
	FOR _k := 1 TO _aCount[_r] DO
		_aRank[_aList[_r, _k]] := _k;
	END_FOR
END_FOR
