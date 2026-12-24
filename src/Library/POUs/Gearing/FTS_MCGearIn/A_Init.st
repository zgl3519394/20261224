// PATH: _root/Device/Plc Logic/Application/Library/POUs/Gearing/FTS_MCGearIn/A_Init
// === IMPLEMENTATION ===
_bPrepareDone:=FALSE;

 _stPathRef:=_stNoPathRef;
 _stPathRef.bCalculateDone:=FALSE;
 _stPrePathRef:=_stNoPathRef;
 
  _fbWaitTon(IN:=FALSE , PT:=tcWaitTime , Q=> , ET=> );
  
  _bDeleteNodeOk:=false;
