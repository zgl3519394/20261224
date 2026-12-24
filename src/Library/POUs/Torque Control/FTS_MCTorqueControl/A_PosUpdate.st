// PATH: _root/Device/Plc Logic/Application/Library/POUs/Torque Control/FTS_MCTorqueControl/A_PosUpdate
// === IMPLEMENTATION ===
stAxis.stNcTOPLC.fActPos:=stAxis.stCodToNCParam.fActualPos+stAxis.stNcTOPLC.nModuloSetTurns*stAxis.stNcTOPLC.fModuloFactor;;
stAxis.stNcTOPLC.fTargetPos:=stAxis.stCodToNCParam.fActualPos;
stAxis.stNcTOPLC.fSetPos:=stAxis.stNcTOPLC.fActPos;
stAxis.stNcTOPLC.fModuloSetPos:=stAxis.stCodToNCParam.fActualPos;
stAxis.stNcTOPLC.nCuRoadID:=stAxis.stCodToNCParam.nRoadID;
