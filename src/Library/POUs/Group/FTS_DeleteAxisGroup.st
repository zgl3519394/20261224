// PATH: _root/Device/Plc Logic/Application/Library/POUs/Group/FTS_DeleteAxisGroup
// === DECLARATION ===
FUNCTION_BLOCK FTS_DeleteAxisGroup
VAR_IN_OUT
	stAxis: ST_Axis;
END_VAR
VAR_INPUT
	bExecute: BOOL;
	nGroupId: UINT;
END_VAR
VAR_OUTPUT
	bDone: BOOL;
	bBusy: BOOL;
	bError: BOOL;
	nErrorID: UDINT;
END_VAR
VAR
	_bParamError: BOOL := FALSE;
	_nStep: INT;
	_nIndex: UINT;
	_nSubIndex: UINT;
	_eGroupType: E_GroupType;
	_stGroupRefNo: ST_GroupRef;
	_fbTrig: R_TRIG;
END_VAR

// === IMPLEMENTATION ===
_fbTrig(CLK:=bExecute , Q=> );
IF _fbTrig.Q AND (_nStep=0) THEN
	_nStep:=10;

END_IF

CASE _nStep  OF 
	0:
	   IF NOT bExecute THEN
			 bDone:=FALSE;
			 bError:=FALSE;
			 nErrorID:=0;
		END_IF
	    RETURN;

    10:
	    bBusy:=TRUE;
	    bError:=FALSE;
	    nErrorID:=0;
	    bDone:=FALSE;
		A_ParamCheck();
	    _nStep:=_nStep+10;
		IF _bParamError  THEN 
			 _nStep:= 100;
			 _bParamError:=FALSE;
		END_IF
	   
	20:
	    IF (GVL_MC.aGroupRef[nGroupId].nCount>=2 )THEN
			// 查找ID 
			FOR _nIndex:=1 TO GVL_MC.MAX_MOVER   DO
				IF (GVL_MC.aGroupRef[nGroupId].aAxisId[_nIndex].nAxisId=stAxis.stNcTOPLC.nAxisId)THEN
					GVL_MC.aGroupRef[nGroupId].aAxisId[_nIndex].nAxisId:=0;
					GVL_MC.aGroupRef[nGroupId].aAxisId[_nIndex].eGroupType:=E_GroupType.GROUPTYPE_NONE;;
					GVL_MC.aGroupRef[nGroupId].nCount:=GVL_MC.aGroupRef[nGroupId].nCount-1;
					FOR _nSubIndex:=_nIndex TO (GVL_MC.MAX_MOVER-1) BY 1  DO
						GVL_MC.aGroupRef[nGroupId].aAxisId[_nSubIndex]:=GVL_MC.aGroupRef[nGroupId].aAxisId[_nSubIndex+1];
						IF (_nSubIndex=(GVL_MC.MAX_MOVER-1))THEN
							GVL_MC.aGroupRef[nGroupId].aAxisId[_nSubIndex+1].nAxisId:=0;
						END_IF
					END_FOR
					EXIT;
				END_IF
			END_FOR
		ELSE
			GVL_MC.aGroupRef[nGroupId].nCount:=0;
			GVL_MC.aGroupRef[nGroupId].aAxisId[1].nAxisId:=0;
			GVL_MC.aGroupRef[nGroupId].aAxisId[1].eGroupType:=E_GroupType.GROUPTYPE_NONE;;
			GVL_MC.aGroupRef[nGroupId].nGroupId:=0;
			GVL_MC.aGroupRef[nGroupId].eGroupType:=E_GroupType.GROUPTYPE_NONE;
			
		END_IF
		stAxis.stAxisStatus.stGroupRef:=_stGroupRefNo;
		bBusy:=FALSE;
		bDone:=TRUE;
		IF NOT bExecute THEN
            _nStep:=_nStep+10;
        ELSE
            _nStep:=0;
        END_IF  
		
    30:
		bDone:=FALSE;
	    _nStep:=0;
	
   100: (************error handle***********)
         bBusy:=FALSE;
	     bError:=TRUE;
	     bDone:=FALSE;
		 _nStep:=0;



END_CASE
