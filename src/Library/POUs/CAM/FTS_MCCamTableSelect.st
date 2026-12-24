// PATH: _root/Device/Plc Logic/Application/Library/POUs/CAM/FTS_MCCamTableSelect
// === DECLARATION ===
FUNCTION_BLOCK FTS_MCCamTableSelect
VAR_IN_OUT
	stMasterAxis: ST_Axis;
	stSlaveAxis: ST_Axis;
	stCamTable: ST_CamRef;
END_VAR
VAR_INPUT
	bExecute: BOOL;
	bPeriodic: BOOL;
	bMasterAbsolute: BOOL;
	bSlaveAbsolute: BOOL;
	nCamTableID: UINT;
END_VAR
VAR_OUTPUT
	bDone: BOOL;
	bBusy: BOOL;
	bError: BOOL;
	nErrorID: UDINT;
	stCamTableID: ST_CamID;
END_VAR
VAR
	_bPathCalDone: BOOL := FALSE;
	_bMaterCamError: BOOL := FALSE;
	_bParamError: BOOL := FALSE;
	_nStep: INT;
	_nIndex: UINT;
	_nPointNum: UINT;
	_nLength: UINT;
	_stCamMasterParam: ST_CamMasterParam;
	_stPathRef: ST_PathRef;
	_stNoPathRef: ST_PathRef;
	_stCamTable: ST_CamCollection;
	_fbTrig: R_TRIG;
	_fbDoneTon: TON;
END_VAR
VAR CONSTANT
	tcDoneTime: TIME := TIME#100ms;
END_VAR

// === IMPLEMENTATION ===
_fbTrig(CLK:=bExecute , Q=> );
IF _fbTrig.Q AND (_nStep=0)THEN
	_nStep:=10;
	
END_IF

CASE _nStep  OF 
	0:
	    IF NOT bExecute  THEN
		   bDone:=FALSE; 
		   bError:=FALSE;
		   nErrorID:=0;
	    END_IF
	    RETURN ;
		
	10:
	    bBusy:=TRUE;        
        bDone:=FALSE;      
        bError :=FALSE;  
        nErrorID :=0;  
		_nStep:=_nStep+10;
		A_ParamCheck();
		IF _bParamError THEN
			_nStep:=100;
			_bParamError:=FALSE;
		END_IF
	20:
	    stCamTableID.bPeriodic:=bPeriodic;
		stCamTableID.bSlaveAbsolute:=bSlaveAbsolute;
		stCamTableID.bMasterAbsolute:=bMasterAbsolute;
	    stCamTableID.fMasterStartPos:=stCamTable.fStartPos;
		stCamTableID.fMasterEndPos:=stCamTable.fEndPos;
		stCamTableID.nPointType:=stCamTable.nPointType;
		stCamTableID.pPointArry:=stCamTable.pPointArry;
		stCamTableID.nElements:=stCamTable.nElements;
		stCamTableID.fMasterMaxVelo:=stCamTable.fMasterMaxVelo;
		IF (stCamTable.nPointType=1)THEN
		   stCamTableID.fSlaveStartPos:=0;
		   stCamTableID.fSlaveEndPos:=0;
	    ELSE
			stCamTableID.fSlaveStartPos:=0;
		    stCamTableID.fSlaveEndPos:=0;
		END_IF 
	    _nStep:=_nStep+10;
	30:
        bBusy:=FALSE;
	    bDone:=TRUE; 
		//_fbDoneTon(IN:=FALSE , PT:= tcDoneTime, Q=> , ET=> );
		IF bExecute THEN 
			_nStep:=0;
		ELSE
			_nStep:=_nStep+10;
		END_IF
	   
   
    40:
       // _fbDoneTon(IN:=TRUE , PT:= tcDoneTime, Q=> , ET=> );
		//IF _fbDoneTon.Q  THEN 
	        bDone:=FALSE;   
            _nStep:=0;
			_fbDoneTon(IN:=FALSE , PT:= tcDoneTime, Q=> , ET=> );
      //  END_IF 
	
	100:
	     bBusy:=FALSE;
	     bError:=TRUE;
	     stSlaveAxis.stAxisStatus.bError:=TRUE;
		 stSlaveAxis.stAxisStatus.nErrorId:=nErrorID;
	     _nStep:=0;
		
END_CASE 
