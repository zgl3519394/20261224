// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Axis/ST_Axis
// === DECLARATION ===
TYPE ST_Axis :
STRUCT
	stNcTOPLC: ST_NcTOPLC_AxisRef;
	stPLCTONC: ST_PLCTONC_AxisRef;
	stAxisStatus: ST_AxisStatus;
	stAxisParam: ST_AxisParameter;
	stCodToNCParam: ST_CodToNCParam;
END_STRUCT
END_TYPE

