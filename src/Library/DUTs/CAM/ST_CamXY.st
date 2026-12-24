// PATH: _root/Device/Plc Logic/Application/Library/DUTs/CAM/ST_CamXY
// === DECLARATION ===
TYPE ST_CamXY :
STRUCT
	///凸轮主轴缩放最小值
	fTableMasterMin: LREAL;
	///凸轮主轴缩放最大值
	fTableMasterMax: LREAL;
	///凸轮从轴缩放最小值
	fTableSlaveMin: LREAL;
	///凸轮从轴缩放最大值
	fTableSlaveMax: LREAL;
	afPoint: ARRAY[0..255, 0..1] OF LREAL;
END_STRUCT
END_TYPE

