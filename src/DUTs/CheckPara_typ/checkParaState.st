// PATH: _root/Device/Plc Logic/Application/DUTs/CheckPara_typ/checkParaState
// === DECLARATION ===
TYPE checkParaState :
STRUCT
	readIsDone :BOOL;//参数读取完成
	checkIsDone : BOOL;//参数校验完成
	checkIsAllOK : UINT;//参数校验通过的模组个数
	paraStatus : ARRAY [1..199] OF UINT;
	paraDate : ARRAY [1..199,1..5] OF UDINT;
END_STRUCT
END_TYPE

