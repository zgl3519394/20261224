// PATH: _root/Device/Plc Logic/Application/DUTs/FTS_typ/hmi_sdo_typ
// === DECLARATION ===
TYPE hmi_sdo_typ :
STRUCT
	sdo_read_buffer : ARRAY [0..9] OF ST_MotorSdoRequest;
	sdo_write_buffer : ARRAY [0..9] OF ST_MotorSdoRequest;
	sdo_read_state : ARRAY [0..9] OF ST_MotorSdoResult;
	sdo_write_state : ARRAY [0..9] OF ST_MotorSdoResult;
END_STRUCT
END_TYPE

