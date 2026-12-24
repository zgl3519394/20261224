// PATH: _root/Device/Plc Logic/Application/SharedMemory/ST_ShmHItf
// === DECLARATION ===
TYPE ST_ShmHItf :
STRUCT
    HMIcmd : hmi_command_typ;
    HMIPara : hmi_parameter_typ;
    HMISdo : hmi_sdo_typ;
    HMIState : hmi_run_status_typ;
    HMIFoe : hmi_foe_typ;
    ScannerCmd : scanner_moveid_cmd_typ;
    ScannerPara : scanner_moveid_para_typ;
    ScannerState : scanner_moveid_state_typ;
    HMISimState : ARRAY[1..256] OF hmi_state_typ;
END_STRUCT
END_TYPE
