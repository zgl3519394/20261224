// PATH: _root/Device/Plc Logic/Application/Library/POUs/Gearing/FTS_GearInPos_V2/A_CommandCheck
// === IMPLEMENTATION ===
//注意优先级，最下面优先级最高

_fbTrig(CLK:=bExecute, Q=> );
IF _fbTrig.Q  AND (_nStep=0)THEN
	_nStep:=10;
	_bPathCalDone:=FALSE;
	IF (NOT stSlaveAxis.stAxisStatus.bEnabled) OR stSlaveAxis.stAxisStatus.bError THEN 
		_nStep:=100;
		bError:=TRUE;
		nErrorID:=30384;
		RETURN;
	END_IF
	IF stMasterAxis.stAxisStatus.bError THEN
		_nStep:=0;
		bError:=TRUE;
		nErrorID:=30385;
		RETURN;
	END_IF
END_IF
//gearout 
_fbGearOutFtrig(CLK:=stSlaveAxis.stAxisStatus.bSynchronizedMotion , Q=> );       //解除耦合,按当前速度运动到目标位置，带防碰撞功能
IF _fbGearOutFtrig.Q  AND (_nStep<>0) THEN          
		bCommandAborted:=TRUE;
	    _nStep:=50;	
	
END_IF
// stop   
IF stSlaveAxis.stAxisStatus.bStopping AND (_nStep<>0)THEN
		bCommandAborted:=TRUE;
		bBusy:=FALSE;
	    bStartSync:=FALSE;
	    bInSync:=FALSE;
	    _nStep:=0;	
		stSlaveAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
END_IF	
// disEnable
_fbEnbleTrig(CLK:=NOT stSlaveAxis.stAxisStatus.bEnabled  , Q=> );
IF _fbEnbleTrig.Q  THEN 
	
	bCommandAborted:=TRUE;
	IF (_nStep=0)THEN
		bBusy:=FALSE;
	    bStartSync:=FALSE;
	    bInSync:=FALSE;
	    _nStep:=0;	
		stSlaveAxis.stAxisStatus.bSynchronizedMotion:=FALSE;
	ELSE
       _nStep:=80;
    END_IF 	
END_IF

