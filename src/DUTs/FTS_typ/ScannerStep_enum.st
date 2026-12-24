// PATH: _root/Device/Plc Logic/Application/DUTs/FTS_typ/ScannerStep_enum
// === DECLARATION ===
{attribute 'qualified_only'}
{attribute 'strict'}
TYPE ScannerStep_enum :
(
	WAIT_COMMAND := 0,
	REINT_MOVER_QUEUE := 1,
	GO_SACNNER_POS :=2,
	SACNNER_MOVER_ID :=3,
	WAIT_GO_SCANNER_POS := 5,
	UPDATA_MOVER_ID :=6,
	ALL_MOVER_COMPLETE := 7,
	POWER_OFF_MOVER := 8,
	REINT_MOVER_LIST := 10,
	STOP_MOVE := 20,
	HALT_SCANNER := 21,
	ERROR := 99
);
END_TYPE

