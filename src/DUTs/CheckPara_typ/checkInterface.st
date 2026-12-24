// PATH: _root/Device/Plc Logic/Application/DUTs/CheckPara_typ/checkInterface
// === DECLARATION ===
TYPE checkInterface :
STRUCT
	checkStart : BOOL;//启动指令
	checkStop : BOOL;//停止指令
	checkReset : BOOL;//复位指令
	checkStatus : checkParaState;//校验结果和状态
END_STRUCT
END_TYPE

