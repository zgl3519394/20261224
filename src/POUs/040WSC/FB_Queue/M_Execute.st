// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Queue/M_Execute
// === DECLARATION ===
METHOD M_Execute : BOOL

// === IMPLEMENTATION ===
 pLocationAhead[1]										:= pLocationAhead1;
 pLocationAhead[2]										:= pLocationAhead2; 
 LocationNumber											:=0;
 iResettingSequence										:=0;
 iHaltSequence           :=0;
 iStartSequence          :=0;
iStopSequence           :=0;
 FOR i:=1 TO config.MAX_STATION DO	 
	 IF pLocationAhead[i] <>0 THEN
		 LocationNumber									:= LocationNumber+1;
	 ELSE
		EXIT;		
	 END_IF	  
 END_FOR

 IF LocationNumber=0 THEN
	 RETURN;
 END_IF
 
CASE  _Configuration.StationMode	 OF
eStationMode.MERGE_MODE:
		M_Merge();
eStationMode.DIVERGE_MODE:
		M_Diverge();
		
eStationMode.FERRY_MODE:
		M_Ferry();
		
eStationMode.GATEWARE_MODE:
		M_GateWay();
ELSE
		M_Pos();
END_CASE 

 
 
   
// 判断动子是否处于限速区间
IF  stMoversReadyToLeave.List[0]>0 THEN
  	FOR i:= 1 TO stMoversReadyToLeave.List[0] DO
		j											:=stMoversReadyToLeave.List[i];		
		rtrigInRange[j](CLK:= control.BasicStatus[j].Status.MonitorStatus.5);
		ftrigInRange[j](CLK:= control.BasicStatus[j].Status.MonitorStatus.5); 
		IF  rtrigInRange[j].Q THEN
			control.BasicControl[j].Para.Velocity					:= _Configuration.Velo_area;
			control.BasicControl[j].Command.MoveAbsolute := TRUE;
		ELSIF  ftrigInRange[j].Q THEN
			control.BasicControl[j].Para.Velocity					:= _Configuration.Velo;
			control.BasicControl[j].Command.MoveAbsolute := TRUE;		
		END_IF	
	END_FOR
END_IF
