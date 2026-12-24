// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/WSC
// === DECLARATION ===
PROGRAM WSC
VAR
    // --- 工位 / 队列 / 动子核心对象 ---
    fbQueue                    : ARRAY[1..config.MAX_STATION] OF FB_Queue;
    fbStation                  : ARRAY[1..config.MAX_STATION] OF FB_Station;
    MoverConfig                : ST_MoverConfiguration;
    fbSortMover                : FB_SortMoverInRoad;
    MachineData                : FTS_Data;

    // --- 启停 / 复位 / HMI 请求与状态机 ---
    xStartRequest              : BOOL;
    xStopRequest               : BOOL;
    xResetRequest              : BOOL;
    bStart                     : BOOL;
    bStop                      : BOOL;
    bReset                     : BOOL;
    bIsStoped                  : BOOL;
    bIsReseted                 : BOOL;
    IsReadyToAutoRun           : BOOL;
    IsStateChange              : BOOL;
    IsAllReset                 : BOOL;
    IsSimulation               : BOOL := TRUE;
    bSimuAutoRun               : BOOL;
    CurrentMode                : INT := 2;
    nAutoStep                  : UINT;
    iStartingSequence          : INT;
    iStoppingSequence          : INT;
    nInitStep                  : UINT;
    DelayCount                 : UINT;
    nS1Mode                    : UINT;
    nS11Mode                   : UINT;
    bPoweroff                  : BOOL;
    bResetHandle               : BOOL;

    // --- 边沿检测与定时器 ---
    rtStart                    : R_TRIG;
    rtStop                     : R_TRIG;
    rtReset                    : R_TRIG;
    rtResetTemp                : R_TRIG;
    fbTrig                     : R_TRIG;
    fbStartEdge                : R_TRIG;
    fbErrTrig                  : R_TRIG;
    xStartAllowed              : BOOL;
    xStartArmed                : BOOL := FALSE;
    xWaitingSecondStart        : BOOL;
    TonMachineOn               : TON;
    TonAborting                : TON;
    TonStation                 : ARRAY[1..config.MAX_STATION] OF TON;
    fbTon                      : TON;
    fbStopTon                  : TON;
    tonStart                   : TON;
    init_flag                  : BOOL;

    // --- 启动中断与静止确认 ---
    xStartupInterrupted        : BOOL;
    xStopIssued                : BOOL;
    xStationStopped            : BOOL;
    xQueueStopped              : BOOL;
    xStartupStill              : BOOL;
    xResetArmed                : BOOL;
    fbStartupStill             : TON;
    fbStartupClear             : TON;
    nStartupMoverCount         : INT;
    nStillReason               : INT;
    nStillMover                : INT;
    nLastStillReason           : INT;
    nLastStillMover            : INT;
    fLastStillSpeed            : LREAL;
    fStopPos                   : LREAL;
    fStopSpeed                 : LREAL;

    // --- 初始化排布与缓存数组 ---
    iMoverIDInRoad             : ARRAY[0..config.MAX_MOVER] OF INT;
    iMoverIDInRoadBuffer3      : ARRAY[0..config.MAX_MOVER] OF INT;
    iMoverIDInRoadBuffer3Temp  : ARRAY[0..config.MAX_MOVER] OF INT;
    iMoverIDInRoadBuffer       : ARRAY[0..config.MAX_MOVER] OF INT;
    iMoverIDInRoadStation      : ARRAY[0..config.MAX_MOVER] OF INT;
    iMoverIDInRoadStationReady : ARRAY[0..config.MAX_MOVER] OF INT;
    arMoverIDInStationLocation : ARRAY[1..config.MAX_STATION, 0..config.MAX_MOVER] OF INT;
    arMoverIDInStationReady    : ARRAY[1..config.MAX_STATION, 0..config.MAX_MOVER] OF INT;
    arMoverIDInQueue           : ARRAY[1..config.MAX_STATION, 0..config.MAX_MOVER] OF INT;
    fPosDeadZone               : LREAL := 2000;
    fModuleFactor              : LREAL := 11280000;
    nSizeA                     : UINT;
    nSizeB                     : UINT;
    nSizeC                     : UINT;

    // --- 循环索引与调试/监控变量 ---
    i                          : INT;
    j                          : INT;
    k                          : INT;
    nTemp                      : INT;
    itest                      : INT;
    CyclicTime                 : ARRAY[1..config.MAX_STATION] OF UDINT;
    fRealDis                   : ARRAY[1..config.MAX_MOVER] OF LREAL;
    aTon                       : ARRAY[1..config.MAX_MOVER] OF TON;

    // --- Trace 诊断日志 ---
    uiWscTraceCycles           : UINT;
    xWscTrace                  : BOOL;
    iTraceLastStart            : INT := -1;
    uiTraceLastAuto            : UINT := 65535;
    uiTraceTransitions         : UINT;
    uiExTraceCycles            : UINT;
    xExTrace                   : BOOL;
END_VAR
// === IMPLEMENTATION ===
IF uiExTraceCycles < 1502 THEN uiExTraceCycles := uiExTraceCycles + 1; END_IF;
	xExTrace := (uiExTraceCycles <= 2) OR (uiExTraceCycles = 1500) OR (uiExTraceCycles = 1501);
IF xExTrace THEN F_ExDeviceTrace('WSC enter'); END_IF;
TonMachineOn(IN:=TRUE , PT:=T#30S , Q=> , ET=> );
IsSimulation:=FALSE;
IF NOT init_flag THEN
	F_ExDeviceTrace(CONCAT('WSC A_33PMDe', ' enter'));
MachineData(bSimluationMode := IsSimulation);
F_ExDeviceTrace(CONCAT('WSC A_33PMDe', ' return'));
	FOR i:=1 TO config.MAX_MOVER BY 1DO
		MoverConfig.StationList[i].SetEnableAll();
		MoverConfig.StationList[i].SetDisable(9);
		
	END_FOR
	FOR i:=1 TO config.MAX_STATION BY 1DO
		SC_FTS.STA_FTS[i].cmdStart := TRUE;
	END_FOR
	k:=1;
	j:=1;
	init_flag := TRUE;
END_IF
IF TonMachineOn.Q THEN
    xWscTrace := uiWscTraceCycles < 2;
    IF xWscTrace THEN
        uiWscTraceCycles := uiWscTraceCycles + 1;
        F_ExDeviceTrace('WSC station loop enter');
    END_IF;
	FOR i:=1 TO config.MAX_STATION DO
		fbQueue[i].P_Configuration						:=MachineData.ActQueueConfigration[i];
		fbStation[i].iResetStationNumber := i;
		fbStation[i].P_Configuration					:=MachineData.ActStationConfigration[i];
		fbStation[i].ID									:= i;
		fbStation[i].CMD_FTS							:=SC_FTS.CMD_FTS[i] ;
	 	SC_FTS.RET_FTS [i] 								:=fbStation[i].RET_FTS;		 
		SC_FTS.StationConfigration[i]					:= fbStation[i].ConfigurationAct;
		IF xWscTrace THEN F_ExDeviceTrace(CONCAT(CONCAT('WSC queue ', INT_TO_STRING(i)), ' enter')); END_IF;
fbQueue[i]();
IF xWscTrace THEN F_ExDeviceTrace(CONCAT(CONCAT('WSC queue ', INT_TO_STRING(i)), ' return')); END_IF;
		IF xWscTrace THEN F_ExDeviceTrace(CONCAT(CONCAT('WSC station ', INT_TO_STRING(i)), ' enter')); END_IF;
fbStation[i](StationList := MoverConfig.StationList);
IF xWscTrace THEN F_ExDeviceTrace(CONCAT(CONCAT('WSC station ', INT_TO_STRING(i)), ' return')); END_IF;
	END_FOR



// add HMI启动、停止、复位
rtStart(CLK:= HItf.HMIcmd.line_start, Q=> );
rtStop(CLK:= HItf.HMIcmd.line_stop, Q=> );
rtReset(CLK:= control.bResetFlag, Q=> );
IF rtStart.Q THEN
	control.bClearFlag:=TRUE;
	xStartRequest:=TRUE;
	itest:=1;
END_IF

IF rtStop.Q THEN
	control.bClearFlag:=TRUE;
	xStopRequest:=TRUE;
	itest:=2;
END_IF

IF rtReset.Q THEN	
	xResetRequest:=TRUE;
	control.bResetFlag:=FALSE;
	itest:=3;
END_IF

// Sample the raw button even while inhibited. Never queue an early press.
fbStartEdge(CLK := xStartRequest);
xWaitingSecondStart := (iStartingSequence = 60) AND IsReadyToAutoRun AND (nAutoStep = 10);
xStartAllowed := GVL_MotorITF.xRuntimeReady AND (GVL_FTS_Status.Outputs.init_state = 8)
    AND (Alarm.fault_message.fault_code = 0) AND NOT xStopRequest AND NOT xResetRequest
    AND NOT IsStateChange
    AND (((iStartingSequence = 0) AND (nAutoStep = 0)) OR xWaitingSecondStart);
bStart := fbStartEdge.Q AND xStartArmed AND xStartAllowed;
// Require a released sample in the current waiting stage.
xStartArmed := xStartAllowed AND NOT xStartRequest;
fbStopTon(IN := xStopRequest, PT := T#100MS);
bStop := fbStopTon.Q;
bReset := xResetRequest;
rtResetTemp(CLK:= bReset, Q=> );
IF rtResetTemp.Q THEN
	Control.SysControl.Command.reset_track := TRUE;
END_IF
//Control.SysControl.Command.reset_track := bReset;
	fbTrig(CLK:=bStop , Q=> );     
fbErrTrig(CLK := (Alarm.fault_message.fault_code <> 0));
// First-stage stop takes precedence over a simultaneous alarm.
IF NOT IsReadyToAutoRun AND ((fbTrig.Q OR fbErrTrig.Q) OR (nAutoStep = 110)) THEN
    IF NOT xStartupInterrupted THEN
        xStartupInterrupted := TRUE;
        xStopIssued := FALSE;
        xResetArmed := FALSE;
        nStartupMoverCount := TO_INT(Control.ActiveMoverCount);
        nAutoStep := 100;
    END_IF
ELSIF NOT xStartupInterrupted THEN
    IF fbTrig.Q THEN nAutoStep := 100; END_IF
    IF fbErrTrig.Q THEN nAutoStep := 200; END_IF
END_IF

IF xStartupInterrupted THEN
    bSimuAutoRun := FALSE;
    bStart := FALSE;
    xStartArmed := FALSE;
    IF (nStartupMoverCount = 0) AND GVL_MotorITF.xRuntimeReady
        AND (GVL_FTS_Status.Outputs.init_state = 8) THEN
        nStartupMoverCount := TO_INT(Control.ActiveMoverCount);
    END_IF
    // First failing condition in the current scan. Keep the last failure for diagnosis.
    nStillReason := 0;
    nStillMover := 0;
    fStopSpeed := 0.0;
    IF NOT GVL_MotorITF.xRuntimeReady THEN
        nStillReason := 1;
    ELSIF GVL_FTS_Status.Outputs.init_state <> 8 THEN
        nStillReason := 2;
    ELSIF (nStartupMoverCount < 1) OR (nStartupMoverCount > config.MAX_MOVER)
        OR (nStartupMoverCount <> TO_INT(Control.ActiveMoverCount)) THEN
        nStillReason := 3;
    ELSE
        FOR i := 1 TO nStartupMoverCount DO
            Control.BasicControl[i].Command.MoveAbsolute := FALSE;
            IF nStillReason = 0 THEN
                fStopPos := Control.BasicStatus[i].Status.ActPosition;
                fStopSpeed := Control.BasicStatus[i].Status.ActVelocity;
                IF (Control.BasicStatus[i].Status.RoadID <> 1)
                    OR NOT ((fStopPos >= 0.0) AND (fStopPos <= 11280000.0)) THEN
                    nStillReason := 4;
                (*ELSIF NOT (ABS(fStopSpeed) <= 500.0) THEN*)
				ELSIF NOT (ABS(fStopSpeed) <= 3000.0) THEN
                    nStillReason := 5;
                END_IF
                IF nStillReason <> 0 THEN nStillMover := i; END_IF
            END_IF
        END_FOR
    END_IF
    IF nStillReason <> 0 THEN
        nLastStillReason := nStillReason;
        nLastStillMover := nStillMover;
        fLastStillSpeed := fStopSpeed;
    END_IF
    xStartupStill := (nStillReason = 0);
    fbStartupStill(IN := xStartupStill AND xStopIssued, PT := T#500MS);
    fbStartupClear(IN := (nAutoStep = 225) AND fbStartupStill.Q
        AND NOT xStopRequest AND NOT xResetRequest AND NOT xStartRequest
        AND (Alarm.fault_message.fault_code = 0), PT := T#3S);
END_IF
// add
tonStart(IN:= xStartRequest OR xStopRequest OR xResetRequest, PT:= T#3S, Q=> , ET=> );
IF tonStart.Q THEN
	xStartRequest:=FALSE;
	xStopRequest:=FALSE;
	xResetRequest:=FALSE;
END_IF
IF bPoweroff THEN
	FOR i:= 1 TO control.ActiveMoverCount BY 1 DO
		control.BasicControl[i].Command.Power := FALSE;
		Control.BasicControl[i].Command.ErrorAcknowledge := FALSE;
	END_FOR
	bPoweroff:=FALSE;
END_IF
IF nAutoStep=225 THEN
	xResetRequest:=FALSE;
END_IF
// 异常停机时，重置寻位
IF bResetHandle THEN
	iStartingSequence := 0;
	IsReadyToAutoRun := FALSE;
	nAutoStep := 0;
	bResetHandle := FALSE;
END_IF
SC_FTS.STA_FTS[1].cmdStart;
SC_FTS.STA_FTS[2].cmdStart;
SC_FTS.STA_FTS[3].cmdStart;
SC_FTS.STA_FTS[4].cmdStart;
SC_FTS.STA_FTS[5].cmdStart;
SC_FTS.STA_FTS[6].cmdStart;
SC_FTS.STA_FTS[7].cmdStart;
SC_FTS.STA_FTS[8].cmdStart;
SC_FTS.STA_FTS[9].cmdStart;
SC_FTS.STA_FTS[10].cmdStart;
//===============
CASE nAutoStep OF 
	0:
	    IF IsReadyToAutoRun THEN
			IF Alarm.fault_message.fault_code=0  THEN 
				nAutoStep:=10;
			ELSE
				nAutoStep:=200;
			END_IF
	    END_IF
	
    10:
	    bReset:=FALSE;  
        FOR i:= 1 TO control.ActiveMoverCount BY 1 DO
			control.BasicControl[i].Command.Power := TRUE;
		END_FOR
	    IF bStart THEN        
			FOR i:= 1 TO config.MAX_STATION BY 1 DO
			    SC_FTS.STA_FTS[i].cmdStart:=TRUE;
				SC_FTS.STA_FTS[i].cmdStop:=FALSE;
		    END_FOR
			nAutoStep:=20;
	    END_IF
		
	20:
	    bSimuAutoRun:=TRUE;
	    
	100:
	    FOR i:= 1 TO config.MAX_STATION BY 1 DO
			 SC_FTS.STA_FTS[i].cmdStop:=TRUE;
			 SC_FTS.STA_FTS[i].cmdStart:=FALSE;
		END_FOR
		bSimuAutoRun:=FALSE;
        nAutoStep:=110;
		
    110:  
	    IF xStartupInterrupted THEN
            // Issue both stop requests immediately. Hold step 10 until standstill.
            IF NOT xStopIssued OR fbStartupStill.Q THEN
                FOR i := 1 TO config.MAX_STATION DO
                    fbStation[i].EnableGetMover := FALSE;
                    fbQueue[i].EnableGetMover := FALSE;
                    xStationStopped := fbStation[i].M_Stop();
                    xQueueStopped := fbQueue[i].M_Stop();
                    IF xStationStopped AND xQueueStopped AND fbStartupStill.Q THEN
                        SC_FTS.STA_FTS[i].stateCurrent := eStationState.STOPPED;
                    ELSE
                        SC_FTS.STA_FTS[i].stateCurrent := eStationState.STOPPING;
                    END_IF
                END_FOR
                xStopIssued := TRUE;
            END_IF
        END_IF
        bIsStoped:=TRUE;
	    FOR i:= 1 TO config.MAX_STATION BY 1 DO
			IF SC_FTS.STA_FTS[i].stateCurrent<> eStationState.STOPPED THEN 
				bIsStoped:=FALSE;
			END_IF
		END_FOR
	    IF bIsStoped AND (NOT xStartupInterrupted OR fbStartupStill.Q) THEN 
			 nAutoStep:=220;
			 FOR i:= 1 TO Control.ActiveMoverCount BY 1 DO
				control.BasicControl[i].Command.Power := FALSE;
			END_FOR
		END_IF
		
    120:
	     FOR i:= 1 TO config.MAX_STATION BY 1 DO 
			SC_FTS.STA_FTS[i].cmdStop:=FALSE;
		 END_FOR
		
		 
	200:  
	    bSimuAutoRun:=FALSE;
        IF Alarm.fault_message.fault_code=0  THEN 
			nAutoStep:=210;
		END_IF
    210:
	    fbTon(IN:=TRUE , PT:=T#3S , Q=> , ET=> );
		IF fbTon.Q THEN 
			nAutoStep:=220;
			fbTon(IN:=FALSE, PT:=T#3S , Q=> , ET=> );
		END_IF
	220:
	   
		bSimuAutoRun:=FALSE;
		
	    IF xStartupInterrupted THEN
            IF xStopRequest OR NOT fbStartupStill.Q THEN
                xResetArmed := FALSE;
            ELSIF NOT xResetRequest THEN
                xResetArmed := TRUE;
            ELSIF xResetArmed THEN
                xResetArmed := FALSE;
                nAutoStep := 225;
            END_IF
        ELSE
        IF bReset THEN        
			nAutoStep:=225;
		END_IF
	 END_IF
    225:
        IF xStartupInterrupted THEN
            IF xStopRequest OR NOT fbStartupStill.Q THEN
                nAutoStep := 220;
            ELSIF fbStartupClear.Q THEN
                FOR i := 1 TO config.MAX_STATION DO
                    SC_FTS.STA_FTS[i].cmdStart := FALSE;
                    SC_FTS.STA_FTS[i].cmdStop := FALSE;
                    SC_FTS.STA_FTS[i].cmdReset := FALSE;
                    SC_FTS.CMD_FTS[i].ControlCmd := EStationCMD.NO_MOVER;
                    TonStation[i](IN := FALSE);
                END_FOR
                // Step 20 of the next explicit start clears and rebuilds the lists.
                IsStateChange := FALSE;
                IsReadyToAutoRun := FALSE;
                iStartingSequence := 0;
                nInitStep := 0;
                DelayCount := 0;
                nAutoStep := 0;
                xStopIssued := FALSE;
                xStartupInterrupted := FALSE;
                fbStartupStill(IN := FALSE, PT := T#500MS);
                fbStartupClear(IN := FALSE, PT := T#3S);
            END_IF
        ELSE
        
	     fbTon(IN:=Alarm.fault_message.fault_code=0, PT:=T#3S , Q=> , ET=> );
		 IF fbTon.Q THEN 
			nAutoStep:=230;
			fbTon(IN:=FALSE, PT:=T#3S , Q=> , ET=> );
		END_IF
	 
	 END_IF
    230:
	     FOR i:= 1 TO config.MAX_STATION BY 1 DO
			 SC_FTS.CMD_FTS[i].ControlCmd:=EStationCMD.NO_MOVER;
			 SC_FTS.STA_FTS[i].cmdStart:=FALSE;
			 SC_FTS.STA_FTS[i].cmdReset:=TRUE;
			 SC_FTS.STA_FTS[i].cmdStop:=FALSE;
			 fbStation[i].M_Execute();
			 fbQueue[i].M_Execute();
			 
		 END_FOR
	     nAutoStep:=240; 
     240:
	     bIsReseted:=TRUE;
		 FOR i:= 1 TO config.MAX_STATION BY 1 DO
			IF SC_FTS.STA_FTS[i].stateCurrent<>eStationState.IDLE THEN 
				bIsReseted:=FALSE;
			END_IF
		END_FOR
		IF bIsReseted THEN 
			nAutoStep:=250; 
		END_IF
	  250:
	     FOR i:= 1 TO config.MAX_STATION BY 1 DO
			SC_FTS.STA_FTS[i].cmdReset:=FALSE;
		 END_FOR
	  
	     nAutoStep:=0; 
END_CASE

IF bSimuAutoRun THEN
	FOR i:=1 TO config.MAX_STATION  BY 1 DO
		IF i = 9 THEN
			
			
			IF SC_FTS.RET_FTS[i].CmdValue = 1 AND  SC_FTS.RET_FTS[i].ControlCmd = EStationCMD.GET_MOVER THEN
				SC_FTS.CMD_FTS[i].ControlCmd := EStationCMD.GIVE_MOVER;
		    ELSE
				SC_FTS.CMD_FTS[i].ControlCmd := EStationCMD.GET_MOVER;
			END_IF
			
		ELSE
			CyclicTime[i] := CyclicTime[i]+20;
			IF SC_FTS.RET_FTS[i].Number = 0 THEN
				SC_FTS.CMD_FTS[i].ControlCmd := EStationCMD.GET_MOVER;
			END_IF
			IF i=1 OR i=10 THEN  
				IF SC_FTS.RET_FTS[i].Number = 0 OR  (SC_FTS.RET_FTS[i].Number=1 AND (SC_FTS.RET_FTS[i].ControlCmd = EStationCMD.NO_MOVER)AND SC_FTS.RET_FTS[i].CmdValue = 0 )THEN
				   SC_FTS.CMD_FTS[i].ControlCmd := EStationCMD.GET_MOVER;
			    END_IF
			END_IF
			IF SC_FTS.RET_FTS[i].CmdValue = 1 AND  SC_FTS.RET_FTS[i].ControlCmd = EStationCMD.GET_MOVER THEN
				TonStation[i].IN := TRUE;
			ELSE
				TonStation[i].IN := FALSE;
			END_IF
			
			IF TonStation[i].Q THEN
				SC_FTS.CMD_FTS[i].ControlCmd := EStationCMD.GIVE_MOVER;
				TonStation[i].IN := FALSE;
				CyclicTime[i] := 0;
			    IF i = 10 AND nS11Mode = 1 THEN
					 nS11Mode := 2;
				ELSIF i = 10 AND nS11Mode = 2 THEN
								nS11Mode := 1;
				END_IF
							
				IF i = 1 AND nS1Mode = 1 THEN
						nS1Mode:= 2;
				ELSIF i = 1 AND nS1Mode = 2 THEN
					 nS1Mode:= 1;
				END_IF
				
			END_IF
		END_IF
	END_FOR
		
	IF nS1Mode = 1 THEN
		TonStation[1](PT:=T#1700MS);
	ELSE
		TonStation[1](PT:=T#1000MS);
	END_IF
	
	IF nS11Mode = 1 THEN
		TonStation[10](PT:=T#1700MS);
	ELSE
		TonStation[10](PT:=T#1000MS);
	END_IF
	
	TonStation[2](PT:=T#400MS);
	TonStation[3](PT:=T#1050MS);
	TonStation[4](PT:=T#1050MS);
	TonStation[5](PT:=T#1050MS);
	TonStation[6](PT:=T#1050MS);
	TonStation[7](PT:=T#1050MS);
	
	
	TonStation[8](PT:=T#400MS);
	TonStation[9](PT:=T#1000MS);
	
END_IF


FOR j:=1 TO Control.ActiveMoverCount-1  BY 1 DO
	fRealDis[j]:=control.vxFTSRef[j+1].stNcTOPLC.fActPos-control.vxFTSRef[j].stNcTOPLC.fActPos;
END_FOR
fRealDis[1]:=control.vxFTSRef[1].stNcTOPLC.fModuloSetPos-control.vxFTSRef[16].stNcTOPLC.fModuloSetPos;

FOR j:=1 TO Control.ActiveMoverCount  BY 1 DO
	aTon[j](IN:=(control.vxFTSRef[j].stAxisStatus.nNcCycleCounter>0) , PT:=t#10s , Q=> , ET=> );
END_FOR
	IF xWscTrace THEN F_ExDeviceTrace(CONCAT('WSC STARTING', ' enter')); END_IF;
IF NOT xStartupInterrupted AND (nAutoStep < 100) THEN STARTING(); END_IF
IF xWscTrace THEN F_ExDeviceTrace(CONCAT('WSC STARTING', ' return')); END_IF;
	IF xWscTrace THEN F_ExDeviceTrace(CONCAT('WSC EXECUTE', ' enter')); END_IF;
EXECUTE();
IF xWscTrace THEN F_ExDeviceTrace(CONCAT('WSC EXECUTE', ' return')); END_IF;
	
END_IF
IF xExTrace THEN F_ExDeviceTrace('WSC end'); IF uiTraceTransitions < 24 AND
       ((iTraceLastStart <> iStartingSequence) OR (uiTraceLastAuto <> nAutoStep)) THEN
        F_ExDeviceTrace(CONCAT(CONCAT('WSC starting=', INT_TO_STRING(iStartingSequence)),
            CONCAT(' auto=', UINT_TO_STRING(nAutoStep))));
        iTraceLastStart := iStartingSequence;
        uiTraceLastAuto := nAutoStep;
        uiTraceTransitions := uiTraceTransitions + 1;
    END_IF;
END_IF;
