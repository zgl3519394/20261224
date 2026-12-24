// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Standard/FTS_MCMoveAbsolute_Std/A_UpstateStatus
// === IMPLEMENTATION ===
stAxis.stAxisStatus.nCycleCounter:=_nCycleCount;

//02.24
_nLastCycleCounter:=_nCycleCount;
_nLastNcCycleCounter:=stAxis.stAxisStatus.nNcCycleCounter_WP;


