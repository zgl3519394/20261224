// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_TrafficManager/A_FaultRelease
// === IMPLEMENTATION ===
_fRel := GVL_Motion.stParam.fFaultRelease * _dt;
FOR _q := 1 TO _n DO
	FOR _k := 0 TO 1 DO
		_aW[_q, _k] := MAX(_aWNew[_q, _k], MAX(0.0, _aW[_q, _k] - _fRel));
		_aWNew[_q, _k] := 0;
	END_FOR
END_FOR
