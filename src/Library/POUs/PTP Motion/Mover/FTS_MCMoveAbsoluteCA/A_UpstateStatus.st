// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Mover/FTS_MCMoveAbsoluteCA/A_UpstateStatus
// === IMPLEMENTATION ===
stAxis.stAxisStatus.nCycleCounter:=_nCycleCount;
//stAxis.stAxisStatus.nCollState.1:=_bCollisionChecked;

stAxis.stAxisStatus.bCollisionStoped:=_bCollisionChecked;

//02.24 NC匹配task
_nLastCycleCounter:=_nCycleCount;
_nLastNcCycleCounter:=stAxis.stAxisStatus.nNcCycleCounter_WP;
