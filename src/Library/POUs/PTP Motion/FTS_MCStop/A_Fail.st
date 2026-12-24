// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/FTS_MCStop/A_Fail
// === IMPLEMENTATION ===
bError := TRUE;
nErrorID := _nFailId;
bBusy := FALSE;
_nState := 2;
stAxis.stAxisStatus.bError := TRUE;
stAxis.stAxisStatus.nErrorId := _nFailId;
stAxis.stPLCTONC.eCommand := E_Command.COMMAND_IDLE;
