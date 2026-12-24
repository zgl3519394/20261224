// PATH: _root/Device/Plc Logic/Application/Library/POUs/Planning/FB_TrajectoryPlanning/Get_TimeRef/Get
// === DECLARATION ===

// === IMPLEMENTATION ===
Get_TimeRef.fTa:=_fTa;
Get_TimeRef.fTv:=_fTv;
Get_TimeRef.fTa:=_fTd;


Get_TimeRef.fT1:=_fTa;
Get_TimeRef.fT2:=_fTv+_fTa;
Get_TimeRef.fT3:=_fTv+_fTa+_fTd;
