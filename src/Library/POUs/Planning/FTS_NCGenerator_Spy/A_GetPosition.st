// PATH: _root/Device/Plc Logic/Application/Library/POUs/Planning/FTS_NCGenerator_Spy/A_GetPosition
// === IMPLEMENTATION ===


IF (stAxis.stPLCTONC.ePlanningMode=E_PlanningMode.PLANNINGMODE_LINEAR)THEN 
    A_LinearPosition();
ELSE
	;
END_IF
