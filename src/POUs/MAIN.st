// PATH: _root/Device/Plc Logic/Application/POUs/MAIN
// === DECLARATION ===
PROGRAM MAIN
VAR
	fbTransferCtr : ARRAY[1..Config.MAX_TRANSFER] OF FB_BasicCtr;
	fbBasicCtr : ARRAY[1..Config.MAX_MOVER] OF FTS_BasicCtr;
	oldActiveStatus : ARRAY[1..Config.MAX_MOVER] OF BOOL;
	TrackAction : FB_TrackAction;
	i: UINT;
	master_moverid : UINT;
	addMoverCount : UINT;
	dynamicMoverStep : UINT;
	initflag:BOOL;
	EstopStep : EmergencyStop;
	runDelay : TON;
	cutPowerDelay :TON;
	road2pos : ARRAY[1..4] OF  LREAL;
	road1pos : ARRAY[1..2] OF LREAL;
	forkRoadPosition : ARRAY[1..2] OF LREAL;
	forkMoverID : ARRAY[1..2] OF UINT;
	forkIndex : UINT;
	transferpos1UpPos : LREAL;
	transferpos1MidPos : LREAL;
	transferpos1DownPos : LREAL;
	transferpos2UpPos : LREAL;
	transferpos2DownPos : LREAL;
	transferpos3LeftPos : LREAL;
	transferpos3RightPos : LREAL;
	btransferpos1UP : BOOL;
	btransferpos1Down : BOOL;
	btransferpos2UP : BOOL;
	btransferpos2Down : BOOL;
	btransferpos3Right : BOOL;
	btransferpos3Left : BOOL;
	btransferpos1UPArrive : BOOL;
	btransferpos1MidArrive : BOOL;
	btransferpos1DownArrive : BOOL;
	btransferpos2UPArrive : BOOL;
	btransferpos2DownArrive : BOOL;
	btransferpos3RightArrive : BOOL;
	btransferpos3LeftArrive : BOOL;
	bStepbyStep : BOOL;
	bActiveStepDebug : BOOL;
	rVelocity : LREAL;
	AutoRunStep : UINT;
	road1moverCount : UINT;
	transferDoneCount:UINT;
	moverDoneCount:UINT;
	bAutoRun : BOOL;
	bAddMoverFlag : BOOL;
	bDeleteMoverFlag : BOOL;
	bLiteInitStatus:BOOL;
	addMoverDelay : TON;
	moveDelay : TON;
	m_hr : HRESULT;
	//自动运行新增变量****************************************************************
	bStop 				: BOOL := FALSE;            // 停止按钮
	lrSetVelocity 		: LREAL := 100000;          // 运行速度
	lrSetAcc 			: LREAL := 1000000;      
	lrSetDec 			: LREAL := 1000000;        

	lrArriveWindow 		: LREAL := 1000;            // 到位位置窗口
	lrStopVelocity 		: LREAL := 50000;           // 到位速度阈值

	nAutoRunStep 		: UINT := 0;                
	bTargetEnd 			: BOOL := FALSE;            // FALSE：去小位置；TRUE：去大位置
	lrTargetPos 		: LREAL := 0;               // 当前目标位置
	bArrived 			: BOOL := FALSE;            // 自定义到位判断结果
	tonAutoRunDelay 	: TON;                      // 到位后停顿

	nMoverList 			: ARRAY[1..10] OF UINT := [1,2,3,4,5,6,7,8,9,10];   // 把现场实际要跑的动子ID写在这里
	nGroupStep 			: UINT := 0;
	
	lrStartPos 			: LREAL := 100000;			//位置可以灵活设置,设置第一个动子的起始位置和终止位置，另外两个动子设置间隔lrOffset
	lrEndPos 			: LREAL := 200000;
	lrOffset        	: LREAL := 1000000;  		// 每个动子间距 （你可改）
	
	bGroupArrived 		: BOOL := FALSE;
	lrTargetPosArr 	 	: ARRAY[1..10] OF LREAL;
	bTargetStage    	: BOOL := FALSE;
	bAutoHasError 		: BOOL := FALSE;            // 是否有动子报错
	nAutoIdx 			: INT := 0;              
	bMoverArrived 		: ARRAY[1..10] OF BOOL;     // 每个动子的到位判断
	bAutoParamOK 		: BOOL := FALSE;            // 参数检查结果	
END_VAR
VAR
	RTrigIns				:ARRAY[0..10]OF R_TRIG;
END_VAR
// === IMPLEMENTATION ===
IF SIZEOF(GVL_FTS_Status.Outputs) = 22 THEN
    IF GVL_FTS_Status.Outputs.line_type <> 0 THEN
        Config.LineType := GVL_FTS_Status.Outputs.line_type;
    END_IF;
    IF GVL_FTS_Status.Outputs.road_period_pos <> 0 THEN
        Config.PeriodPosition := GVL_FTS_Status.Outputs.road_period_pos;
    END_IF;
END_IF;

IF NOT(initflag) THEN
	control.SysControl.Status.running_status := 3;
	FOR i:=1 TO Config.MAX_MOVER BY 1 DO
		Control.BasicControl[i].Para.JogVelocity := 100000;
		Control.BasicControl[i].Para.Velocity := 200000;
		Control.BasicControl[i].Para.Acceleration := 2000000;
		Control.BasicControl[i].Para.Deceleration := 2000000;
		Control.BasicControl[i].Para.Gap := 20000;
		Control.BasicStatus[i].Status.MonitorStatus.1 := TRUE;
		oldActiveStatus[i] := TRUE;
	END_FOR
	Control.TransferBasicControl[1].Para.JogVelocity := 10000;
	Control.TransferBasicControl[1].Para.Velocity := 100000;
	Control.TransferBasicControl[1].Para.Acceleration := 1000000;
	Control.TransferBasicControl[1].Para.Deceleration := 1000000;
	
	Control.TransferBasicControl[2].Para.JogVelocity := 200000;
	Control.TransferBasicControl[2].Para.Velocity := 200000;
	Control.TransferBasicControl[2].Para.Acceleration := 10000000;
	Control.TransferBasicControl[2].Para.Deceleration := 10000000;

	transferpos1UpPos := 276161;
	transferpos1MidPos := 96161;
	transferpos1DownPos := 186161;
	transferpos2UpPos := -438000;
	transferpos2DownPos := -38600;
	//transferpos3LeftPos := 0;
	//transferpos3RightPos := 1450000;
	
	road2pos[1] := 160000;
	road2pos[2] := 320000;
	road2pos[3] := 640000;
	road2pos[4] := 800000;
	
	road1pos[1] := 131888;
	road1pos[2] := 332612;
	bAddMoverFlag := FALSE;
	initflag := TRUE;
	runDelay.IN := TRUE;
END_IF

IF runDelay.Q THEN
	
	Safety();
	(****************************************************)
	IF control.SimulationMode THEN
		control.SimulationMoverCount := Control.SysControl.Para.simulation_mover_count;
		FOR i:=1 TO control.SimulationMoverCount BY 1 DO
			(****************************************************)
			master_moverid := LREAL_TO_UINT(Control.BasicControl[i].Para.MasterID);
			IF master_moverid > Control.SimulationMoverCount THEN
				master_moverid := i;
			END_IF
			
			fbBasicCtr[i].activeSimulation := TRUE;
			fbBasicCtr[i].linetype := config.LineType;
			fbBasicCtr[i].periodPosition := config.PeriodPosition;
			fbBasicCtr[i].moverID := i;
			fbBasicCtr[i](
				BasicControl:= Control.BasicControl[i], 
				vxAxis:= Control.vxFTSRef[i], 
				masterAxis := Control.vxFTSRef[master_moverid],
				BasicStatus :=Control.BasicStatus[i]);
			
			control.BasicStatus[i].Status.ActPosition := Control.vxFTSRef[i].stNcTOPLC.fModuloSetPos;
			Control.BasicStatus[i].Status.ActVelocity := Control.vxFTSRef[i].stNcTOPLC.fSetVelo;
			Control.BasicStatus[i].Status.RoadID := Control.vxFTSRef[i].stNcTOPLC.nCuRoadID;
		END_FOR
		//接驳线的调度控制
		FOR i:=1 TO config.MAX_TRANSFER BY 1 DO 
			fbTransferCtr[i].HomeActive := FALSE;
			fbTransferCtr[i](BasicControl:= Control.TransferBasicControl[i], 
				vxAxis:= Control.TransferRef[i], 
				BasicStatus :=Control.TransferBasicStatus[i]);
				
			control.TransferBasicStatus[i].Status.ActPosition := Control.TransferRef[i].stNcToPlc.fSetPos;
			Control.TransferBasicStatus[i].Status.ActVelocity := Control.TransferRef[i].stNcToPlc.fSetVelo;	
		END_FOR
		
	ELSE//非仿真模式
		addMoverCount := 0;
		FOR i:=1 TO Control.ActiveMoverCount BY 1 DO
			master_moverid := LREAL_TO_UINT(Control.BasicControl[i].Para.MasterID);
			IF master_moverid > Control.ActiveMoverCount OR master_moverid = 0 THEN
				master_moverid := i;
			END_IF
			
			fbBasicCtr[i].activeSimulation := FALSE;
			fbBasicCtr[i].linetype := config.LineType;
			fbBasicCtr[i].periodPosition := config.PeriodPosition;
			fbBasicCtr[i].moverID := i;
			fbBasicCtr[i](
			BasicControl:= Control.BasicControl[i], 
			vxAxis:= Control.vxFTSRef[i], 
			masterAxis := Control.vxFTSRef[master_moverid],
			BasicStatus :=Control.BasicStatus[i]);
		END_FOR
		FOR i:=1 TO config.MAX_TRANSFER BY 1 DO 
			fbTransferCtr[i].HomeActive := FALSE;
			fbTransferCtr[i].HomeActive := FALSE;
 			fbTransferCtr[i](BasicControl:= Control.TransferBasicControl[i], 
				vxAxis:= Control.TransferRef[i], 
				BasicStatus :=Control.TransferBasicStatus[i]);	
				
				//新增部分
			RTrigIns[0](CLK:=fbTransferCtr[2].MC_MoveAdditive_0.bDone , Q=> );
			IF RTrigIns[0].Q THEN
				Control.TransferBasicPositioned[2]:=TRUE;
				Control.TransferBasicControl[2].Para.Postion:=Control.TransferBasicStatus[2].Status.ActPosition;
			END_IF
			RTrigIns[1](CLK:=Control.TransferBasicControl[2].Command.MoveAdditive, Q=> );
			IF RTrigIns[1].Q THEN
				Control.TransferBasicPositioned[2]:=FALSE;
			END_IF
		END_FOR
		IF Control.SysControl.Command.reset_track THEN
			TrackAction.TrackReset(TRUE);
			Control.SysControl.Command.reset_track := FALSE; 
			control.EmergencyReset := TRUE;
			FOR i:=1 TO Control.ActiveMoverCount BY 1 DO
				Control.BasicControl[i].Command.ErrorAcknowledge := TRUE;
			END_FOR
			
			FOR i:=1 TO config.MAX_TRANSFER BY 1 DO 
				Control.TransferBasicControl[i].Command.ErrorAcknowledge := TRUE;
			END_FOR
		END_IF
		
		IF Control.SysControl.Command.init_track THEN
			TrackAction.InitTrack(TRUE);
			Control.SysControl.Command.init_track := FALSE;
		END_IF

		IF Control.SysControl.Command.remove_track THEN
			TrackAction.RemoveTrack(TRUE);
			Control.SysControl.Command.remove_track := FALSE;
		END_IF
		DynamicUpdataMover();//动态增删动子
	END_IF // not simlulation
	//DemoRun();
	//AutoRun();
	//ThreeMoverAutoRun();
	//TenMoverAutoRun();
END_IF // start delay
runDelay(PT := T#20S);




