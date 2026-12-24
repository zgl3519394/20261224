// PATH: _root/Device/Plc Logic/Application/DUTs/WSC_typ/ST_StationInterface
// === DECLARATION ===
TYPE ST_StationInterface :
STRUCT
	cmdReset   :BOOL;
	cmdStart   :BOOL;
	cmdStop    :BOOL;
	cmdAbort   :BOOL;
	cmdClear   :BOOL;
	cmdHold    :BOOL;
	cmdUnHold  :BOOL;
	stateCurrent : eStationState;
END_STRUCT
END_TYPE

