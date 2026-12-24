// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Standard/FTS_MCJog_Std/A_UpstateStatus
// === IMPLEMENTATION ===

//02.24 NC匹配task
_nLastCycleCounter:=_nCycleCount;
_nLastNcCycleCounter:=stAxis.stAxisStatus.nNcCycleCounter_WP;
