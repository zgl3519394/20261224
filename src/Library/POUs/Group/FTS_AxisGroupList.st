// PATH: _root/Device/Plc Logic/Application/Library/POUs/Group/FTS_AxisGroupList
// === DECLARATION ===
{attribute 'no_assign'}
FUNCTION_BLOCK FTS_AxisGroupList
VAR_IN_OUT
	aRoadRef: ARRAY[1..GVL_MC.cRoadNum] OF ST_RoadRef;
	aAxis: ARRAY[1..GVL_MC.MAX_MOVER] OF ST_Axis;
END_VAR
VAR_INPUT
	bExecute: BOOL;
	///road 路径
	sJsonPath: STRING;
END_VAR
VAR_OUTPUT
	bDone: BOOL;
	bBusy: BOOL;
	bError: BOOL;
	nErrorID: UDINT;
	hrErrorCode: HRESULT;
END_VAR
VAR
	_bLoaded: BOOL;
	_bLoad: BOOL;
	_bHasMember: BOOL;
	_bSameCount: BOOL := FALSE;
	_bRoadNumErr:bool:=false;
	_nCount: UINT;
	_nRoadNum: UINT;
	_nMoverNum: UINT;
	_nIndex: UINT;
	_nSubIndex: UINT;
	_nIndex_i: UINT;
	_nIndex_j: UINT;
	_nSysType: UINT;
	_nStep: INT;
	_nArraySize: UINT;
	_nRoadID: UINT;
	_fRoadLenth: REAL;
	_aRoadCount: ARRAY[1..GVL_MC.cRoadNum] OF UINT;
	///_aRoad: ARRAY[1..GVL_MC.cRoadNum] OF ST_Road;
	_sJsonRoot: SJsonValue;
	_sJsonProp: SJsonValue;
	_sJsonSubRoot: SJsonValue;
	_pJsonValue: PVOID;
	_fbTrig: R_TRIG;
	_fbJson: FB_JsonDomParser;
	_stAxis: ST_Axis;
	///_aAxisGroup: ARRAY[1..GVL_MC.cRoadNum] OF ST_AxisGroup;
	_fbDoneTon: TON;
END_VAR
VAR CONSTANT
	///nGroupNum: UINT := 8;
	tcDoneTime: TIME := TIME#100ms;
END_VAR

// === IMPLEMENTATION ===
// 位置从小到大排列
//A_Init();
