// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Planning/ST_SParam
// === DECLARATION ===
TYPE ST_SParam :
STRUCT
	///加速段加加速时长
	fTj1: LREAL;
	///减速段加加速度时长
	fTj2: LREAL;
	fTa: LREAL;
	fTd: LREAL;
	fTv: LREAL;
	fT: LREAL;
	fQ_0: LREAL;
	fQ_1: LREAL;
	fV_0: LREAL;
	fV_1: LREAL;
	///运行时最大速度
	fVlim: LREAL;
	fAmax: LREAL;
	fAmin: LREAL;
	///运行时加速段最大加速度
	fA_LimAcc: LREAL;
	///运行时减速段最大加速度
	fA_LimDec: LREAL;
	fJmax: LREAL;
	fJmin: LREAL;
END_STRUCT
END_TYPE

