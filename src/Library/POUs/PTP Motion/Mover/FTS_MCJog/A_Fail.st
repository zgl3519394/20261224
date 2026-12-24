// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Mover/FTS_MCJog/A_Fail
// === IMPLEMENTATION ===
bError := TRUE;
nErrorID := _nFailId;
bBusy := FALSE;
_nState := 3;
stAxis.stAxisStatus.bError := TRUE;
stAxis.stAxisStatus.nErrorId := _nFailId;
stAxis.stPLCTONC.eCommand := E_Command.COMMAND_IDLE;
