// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Motion/ST_McRoadSeg
// === DECLARATION ===
/// 坐标框架中的一段 road：s = fOffset + fSign * p
TYPE ST_McRoadSeg :
STRUCT
	nRoadId: UINT;
	fLength: LREAL;
	fOffset: LREAL;
	/// +1 或 -1
	fSign: LREAL;
	fSMin: LREAL;
	fSMax: LREAL;
END_STRUCT
END_TYPE

