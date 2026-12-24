// PATH: _root/Device/Plc Logic/Application/Library/POUs/PTP Motion/Mover/FTS_MCMoveAdditive/A_Fail
// === IMPLEMENTATION ===
bError := TRUE;
nErrorID := _nFailId;
bBusy := FALSE;
bActive := FALSE;
_nState := 2;
stAxis.stAxisStatus.bError := TRUE;
stAxis.stAxisStatus.nErrorId := _nFailId;
stAxis.stPLCTONC.eCommand := E_Command.COMMAND_IDLE;
