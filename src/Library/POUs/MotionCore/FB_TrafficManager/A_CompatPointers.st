// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_TrafficManager/A_CompatPointers
// === IMPLEMENTATION ===
// 兼容 V1：pPremover = 同 road 上 road 正方向的下一个动子，pAftermover = 反方向
_nR := _aObsRoad[_i];
_nRk := _aRank[_i];
_nCnt := _aCount[_nR];
GVL_Motion.apAxis[_i]^.stAxisStatus.pPremover := 0;
GVL_Motion.apAxis[_i]^.stAxisStatus.pAftermover := 0;
IF _nRk < _nCnt THEN
	GVL_Motion.apAxis[_i]^.stAxisStatus.pPremover := GVL_Motion.apAxis[_aList[_nR, _nRk + 1]];
ELSIF _refSh.stFrame.bCyclic AND _nCnt > 1 THEN
	GVL_Motion.apAxis[_i]^.stAxisStatus.pPremover := GVL_Motion.apAxis[_aList[_nR, 1]];
END_IF
IF _nRk > 1 THEN
	GVL_Motion.apAxis[_i]^.stAxisStatus.pAftermover := GVL_Motion.apAxis[_aList[_nR, _nRk - 1]];
ELSIF _refSh.stFrame.bCyclic AND _nCnt > 1 THEN
	GVL_Motion.apAxis[_i]^.stAxisStatus.pAftermover := GVL_Motion.apAxis[_aList[_nR, _nCnt]];
END_IF
