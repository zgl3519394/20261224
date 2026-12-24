// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Station/M_Execute
// === DECLARATION ===
METHOD M_Execute : BOOL

// === IMPLEMENTATION ===
iResettingSequence		:=0;
iHaltSequence           :=0;
iStopSequence           :=0;
IF pLocationAhead1=0 THEN
	RETURN ;
END_IF 

CASE  ConfigurationSet.StationMode	 OF
eStationMode.STATION_MODE_VELO:
		M_Station_Velo();		
eStationMode.STATION_MODE_MULTIPOS:
		M_Station_MultPos();	
eStationMode.BYPASS_MODE:
		M_Station_ByPass();
eStationMode.T_MODE:
		M_TStation();
eStationMode.DISTANCE_MODE:
		M_Station_Distance();
eStationMode.GATEWARE_MODE:
		M_Station_GateWay();
ELSE
		M_Station_Pos();
END_CASE 


// Change the velocity of mover while moving on the curve 
IF  _MoversInLocation.List[0]>0
	AND CMD_FTS.ControlCmd =EStationCMD.GET_MOVER  
	AND RET_FTS.CmdValue <>1   
	THEN
	FOR i:= 1 TO _MoversInLocation.List[0] DO
		j											:=_MoversInLocation.List[i];		 
		rtrigInRange[j](CLK:= control.BasicStatus[j].Status.MonitorStatus.5);
		ftrigInRange[j](CLK:= control.BasicStatus[j].Status.MonitorStatus.5); 
		IF  rtrigInRange[j].Q THEN
			control.BasicControl[j].Para.Velocity					:= ConfigurationAct.Velo_area;
			control.BasicControl[j].Command.MoveAbsolute := TRUE;
		ELSIF  ftrigInRange[j].Q THEN
			control.BasicControl[j].Para.Velocity					:= ConfigurationAct.Velo;
			control.BasicControl[j].Command.MoveAbsolute := TRUE;		
		END_IF		 
	END_FOR	
END_IF
