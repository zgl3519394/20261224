// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FB_OnlineGenerator/M_Done
// === DECLARATION ===
METHOD M_Done

// === IMPLEMENTATION ===
stExt.stStatus.nDoneSeq := _nLatchedSeq;
_bCmdActive := FALSE;
