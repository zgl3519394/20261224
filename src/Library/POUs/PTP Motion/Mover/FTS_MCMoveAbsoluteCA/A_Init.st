// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Mover/FTS_MCMoveAbsoluteCA/A_Init
// === IMPLEMENTATION ===
_nCycleCount:=0;
//_bStartSametime:=FALSE;
_bSegOver:=FALSE;
_bPreGeneSegDone:=FALSE;
//_bSameVelo:=FALSE;
//_bPathSafe:=FALSE; 
_bCollisionChecked:=FALSE;
_bPathCalDone:=FALSE;
//_stPathRef.bCalculateDone:=FALSE;
_fDistance:=0;
_fPrePosition:=0;
//_bAutoFillIn :=FALSE;

//_bDyPathCalOk:=FALSE;
//_bDyPathUpdate:=FALSE;

 _bPreGeneSegDone:=false;

_fDyPathDis1:=0;
_fDyPathDis2:=0;
(**********路径清除**************)

 //_stPathRef.aExecutablePath:=_aNoPath;
//_stPathRef.aSafePath:=_aNoPath;
//_stPathRef.aPreplannedPath:=_aNoPath;

//_stPathRef:=_stNoPathRef;
//_stPrePathRef:=_stNoPathRef;
