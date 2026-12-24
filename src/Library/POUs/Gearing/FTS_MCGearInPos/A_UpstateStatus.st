// PATH: _root/Device/Plc Logic/Application/Library/POUs/Gearing/FTS_MCGearInPos/A_UpstateStatus
// === IMPLEMENTATION ===
//02.24
_nLastCycleCounter:=_nCycleCount;
_nLastNcCycleCounter:=stSlaveAxis.stAxisStatus.nNcCycleCounter_WP;
