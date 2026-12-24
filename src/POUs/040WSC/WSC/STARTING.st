// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/WSC/STARTING
// === DECLARATION ===
METHOD STARTING : BOOL
VAR_INPUT
END_VAR

VAR
	transferpos2InPos: LREAL;	
	
END_VAR
// === IMPLEMENTATION ===
IF IsStateChange THEN
	iStartingSequence := 10;
	IsStateChange := FALSE;      
END_IF

CASE iStartingSequence OF
	0:
	    IF bStart AND Alarm.fault_message.fault_code=0 AND  GVL_FTS_Status.Outputs.init_state=8   THEN 
			iStartingSequence := 10;
		END_IF
		
		
	10:
		iMoverIDInRoad[0] := 0; 
		IsReadyToAutoRun := FALSE;
		 bSimuAutoRun:=FALSE;
		



		IF IsSimulation THEN
			iStartingSequence := 11;
		ELSE
			iStartingSequence := 15;
		END_IF
		iStartingSequence := 11;
	11:
		
		FOR i:= 1 TO config.MAX_TRANSFER BY 1 DO
			control.TransferBasicControl[i].Command.Power := TRUE;
		END_FOR
		FOR i:= 1 TO Control.SimulationMoverCount BY 1 DO
			control.BasicControl[i].Command.Power := TRUE;
		END_FOR
		iStartingSequence := 12;
		
	12:
		FOR i:= 1 TO control.SimulationMoverCount BY 1 DO
			control.BasicControl[i].Para.HomePosition := i*400000;
			control.BasicControl[i].Para.SimuRoadID := 1;
			control.BasicControl[i].Command.Home := TRUE;
		END_FOR
		IF DelayCount < 100 THEN
			DelayCount := DelayCount+1;
		ELSE
			DelayCount :=0;
			
			iStartingSequence := 15; 
			nInitStep:=5;
		END_IF
	15:
	   fModuleFactor :=11280000;

CASE nInitStep  OF 
	0:
	     ;
	
		 
    5:
	     nSizeA:=SIZEOF(arMoverIDInQueue);
		 nSizeB:=SIZEOF(arMoverIDInStationLocation);
		 nSizeC:=SIZEOF(arMoverIDInStationReady);
		MEMSET(destAddr:=ADR(arMoverIDInQueue),fillByte:=0,n:=SIZEOF(arMoverIDInQueue)); 
		MEMSET(destAddr:=ADR(arMoverIDInStationLocation),fillByte:=0,n:=SIZEOF(arMoverIDInStationLocation));
        MEMSET(destAddr:=ADR(arMoverIDInStationReady),fillByte:=0,n:=SIZEOF(arMoverIDInStationReady));
		MEMSET(destAddr:=ADR(iMoverIDInRoadBuffer3),fillByte:=0,n:=SIZEOF(iMoverIDInRoadBuffer3));
		MEMSET(destAddr:=ADR(iMoverIDInRoadBuffer3Temp),fillByte:=0,n:=SIZEOF(iMoverIDInRoadBuffer3Temp));
	    nInitStep:=10;
	
	10:
        FOR i:= 2 TO config.MAX_STATION BY 1 DO
			  
			  FOR nTemp:= 1 TO  control.ActiveMoverCount BY 1 DO
				   
				   IF i=3 THEN    
					   IF control.BasicStatus[nTemp].Status.ActPosition>=0 
                            AND (control.BasicStatus[nTemp].Status.ActPosition)<= (MachineData.ActQueueConfigration[i].Pos+fPosDeadZone)  THEN 
							
							
							iMoverIDInRoadBuffer3[0]:=iMoverIDInRoadBuffer3[0]+1;
							iMoverIDInRoadBuffer3[iMoverIDInRoadBuffer3[0]]:=nTemp;
					   ELSIF control.BasicStatus[nTemp].Status.ActPosition> (MachineData.ActQueueConfigration[i].Pos+fPosDeadZone) 
							AND control.BasicStatus[nTemp].Status.ActPosition<=(MachineData.ActStationConfigration[i].PositionsPara[1].Data+fPosDeadZone)  THEN
							arMoverIDInStationLocation[i,0]:=arMoverIDInStationLocation[i,0]+1;
							arMoverIDInStationLocation[i,arMoverIDInStationLocation[i,0]]:=nTemp;
					  



					   ELSIF control.BasicStatus[nTemp].Status.ActPosition> (MachineData.ActStationConfigration[i-1].PositionsPara[1].Data+fPosDeadZone) 
							AND (control.BasicStatus[nTemp].Status.ActPosition)<= fModuleFactor  THEN 
							arMoverIDInQueue[i,0]:=arMoverIDInQueue[i,0]+1;
							arMoverIDInQueue[i,arMoverIDInQueue[i,0]]:=nTemp;
					   ELSE
						   ;
					   END_IF 
				   ELSIF i=10 THEN   
					   IF control.BasicStatus[nTemp].Status.ActPosition> (MachineData.ActStationConfigration[i-1].PositionsPara[1].Data+fPosDeadZone) 
							AND control.BasicStatus[nTemp].Status.ActPosition<= (MachineData.ActQueueConfigration[i].Pos+fPosDeadZone)  THEN 
							arMoverIDInQueue[i,0]:=arMoverIDInQueue[i,0]+1;
							arMoverIDInQueue[i,arMoverIDInQueue[i,0]]:=nTemp;
					   ELSIF control.BasicStatus[nTemp].Status.ActPosition> (MachineData.ActQueueConfigration[i].Pos+fPosDeadZone) 
							AND control.BasicStatus[nTemp].Status.ActPosition<=(MachineData.ActStationConfigration[i].PositionsPara[2].Data+fPosDeadZone)  THEN
							arMoverIDInStationLocation[i,0]:=arMoverIDInStationLocation[i,0]+1;
							arMoverIDInStationLocation[i,arMoverIDInStationLocation[i,0]]:=nTemp;
					   ELSE
						   ;
					   END_IF 
				   ELSIF i=2 THEN 
					 
					   IF control.BasicStatus[nTemp].Status.ActPosition> (MachineData.ActStationConfigration[i-1].PositionsPara[2].Data+fPosDeadZone) 
							AND control.BasicStatus[nTemp].Status.ActPosition<= (MachineData.ActQueueConfigration[i].Pos+fPosDeadZone)  THEN 
							arMoverIDInQueue[i,0]:=arMoverIDInQueue[i,0]+1;
							arMoverIDInQueue[i,arMoverIDInQueue[i,0]]:=nTemp;
					   ELSIF control.BasicStatus[nTemp].Status.ActPosition> (MachineData.ActQueueConfigration[i].Pos+fPosDeadZone) 
							AND control.BasicStatus[nTemp].Status.ActPosition<=(MachineData.ActStationConfigration[i].PositionsPara[1].Data+fPosDeadZone)  THEN
							arMoverIDInStationLocation[i,0]:=arMoverIDInStationLocation[i,0]+1;
							arMoverIDInStationLocation[i,arMoverIDInStationLocation[i,0]]:=nTemp;
					   



					   ELSE
						   ;
					   END_IF
				   ELSE
					   IF control.BasicStatus[nTemp].Status.ActPosition> (MachineData.ActStationConfigration[i-1].PositionsPara[1].Data+fPosDeadZone) 
							AND control.BasicStatus[nTemp].Status.ActPosition<= (MachineData.ActQueueConfigration[i].Pos+fPosDeadZone)  THEN 
							arMoverIDInQueue[i,0]:=arMoverIDInQueue[i,0]+1;
							arMoverIDInQueue[i,arMoverIDInQueue[i,0]]:=nTemp;
					   ELSIF control.BasicStatus[nTemp].Status.ActPosition> (MachineData.ActQueueConfigration[i].Pos+fPosDeadZone) 
							AND control.BasicStatus[nTemp].Status.ActPosition<=(MachineData.ActStationConfigration[i].PositionsPara[1].Data+fPosDeadZone)  THEN
							arMoverIDInStationLocation[i,0]:=arMoverIDInStationLocation[i,0]+1;
							arMoverIDInStationLocation[i,arMoverIDInStationLocation[i,0]]:=nTemp;
					   



					   ELSE
						   ;
					   END_IF
				   
				   END_IF
				   
				  
			  END_FOR
			  
		END_FOR
        nInitStep:=20;

    20:  
	    

		
        FOR nTemp:= 1 TO  control.ActiveMoverCount BY 1 DO
				   

				   IF control.BasicStatus[nTemp].Status.ActPosition> (MachineData.ActStationConfigration[10].PositionsPara[2].Data+fPosDeadZone) 
                        AND control.BasicStatus[nTemp].Status.ActPosition<= (MachineData.ActQueueConfigration[1].Pos+fPosDeadZone)  THEN 
					    arMoverIDInQueue[1,0]:=arMoverIDInQueue[1,0]+1;
						arMoverIDInQueue[1,arMoverIDInQueue[1,0]]:=nTemp;
				   ELSIF control.BasicStatus[nTemp].Status.ActPosition> (MachineData.ActQueueConfigration[1].Pos+fPosDeadZone) 
                        AND control.BasicStatus[nTemp].Status.ActPosition<= (MachineData.ActStationConfigration[1].PositionsPara[2].Data+fPosDeadZone)  THEN 
					    arMoverIDInStationLocation[1,0]:=arMoverIDInStationLocation[1,0]+1;
						arMoverIDInStationLocation[1,arMoverIDInStationLocation[1,0]]:=nTemp;
					   
				   ELSE 
					   ;
				   END_IF
				   
	    END_FOR
	    nInitStep:=30;

   30:  

       nInitStep:=40;
	   
   40:
       FOR i:= 1 TO config.MAX_STATION BY 1 DO
		   
		   fbSortMover(ascending := FALSE,p_List := ADR(arMoverIDInStationLocation[i,0]));
		  
	   END_FOR
       nInitStep:=50;
    50:
       FOR i:= 1 TO config.MAX_STATION BY 1 DO
	       fbSortMover(ascending := FALSE,p_List := ADR(arMoverIDInQueue[i,0]));
	   END_FOR
	  
       nInitStep:=60;
	60:
	   
	   fbSortMover(ascending := FALSE,p_List := ADR(iMoverIDInRoadBuffer3));
       nInitStep:=70;
	70: 
	   
	  iMoverIDInRoadBuffer3Temp[0]:=arMoverIDInQueue[3,0]+iMoverIDInRoadBuffer3[0];
	  IF iMoverIDInRoadBuffer3[0]<>0 THEN 
		   FOR i:= 1 TO iMoverIDInRoadBuffer3[0] BY 1 DO
			   iMoverIDInRoadBuffer3Temp[i]:=iMoverIDInRoadBuffer3[i];
		   END_FOR
	       IF arMoverIDInQueue[3,0]<>0 THEN 
			   FOR i:= 1 TO arMoverIDInQueue[3,0] BY 1 DO
			      iMoverIDInRoadBuffer3Temp[i+iMoverIDInRoadBuffer3[0]]:=arMoverIDInQueue[3,i];
		       END_FOR
		   
		   END_IF
		   MEMCPY(destAddr:=ADR(arMoverIDInQueue[3,0] ) , srcAddr:=ADR(iMoverIDInRoadBuffer3Temp) , n:=SIZEOF(iMoverIDInRoadBuffer3Temp) );
		   
	  END_IF
	   nInitStep:=80;
	   
	80:
	    nInitStep:=0;
	
END_CASE
	   IF nInitStep=0 THEN 
	      iStartingSequence := 20; 
	   END_IF
	20:
		






		FOR i:= 1 TO config.MAX_STATION BY 1 DO
			fbQueue[i].M_Clearing();
			fbStation[i].M_Clearing();
			SC_FTS.CMD_FTS[i].ControlCmd:=EStationCMD.NO_MOVER;
			fbStation[i].M_Execute();
			fbQueue[i].M_Execute();
			SC_FTS.STA_FTS[i].cmdStart:=TRUE;
			
		END_FOR
		iStartingSequence := 30;
		
	30:
		
		
         
	    FOR i:= 1 TO config.MAX_STATION BY 1 DO
			
			MEMCPY(destAddr:=ADR(iMoverIDInRoadBuffer ) , srcAddr:=ADR(arMoverIDInQueue[i,0]) , n:=SIZEOF(iMoverIDInRoadBuffer) );
			fbQueue[i].M_InitializeReadyList(iMoverIDInRoadBuffer );
			MEMCPY(destAddr:=ADR(iMoverIDInRoadStation ) , srcAddr:=ADR(arMoverIDInStationLocation[i,0]) , n:=SIZEOF(iMoverIDInRoadStation) );

		    fbStation[i].M_InitializeLocalList(iMoverIDInRoadStation);
			MEMCPY(destAddr:=ADR(iMoverIDInRoadStationReady ) , srcAddr:=ADR(arMoverIDInStationReady[i,0]) , n:=SIZEOF(iMoverIDInRoadStationReady) );
			fbStation[i].M_InitializeReadyList(iMoverIDInRoadStationReady);
			
		 
		END_FOR
		iStartingSequence := 40;
		
	40:
	    FOR i:= 1 TO config.MAX_STATION BY 1 DO
			fbStation[i].pLocationAhead1:=fbQueue[i].pLocationThis;
		END_FOR
		
		FOR i:= 2 TO config.MAX_STATION BY 1 DO
			fbQueue[i].pLocationAhead1 := fbStation[i-1].pLocationThis;
		END_FOR
		
		
		fbQueue[1].pLocationAhead1 := fbStation[config.MAX_STATION].pLocationThis;
	    iStartingSequence := 50;
		
	50:
		IsAllReset := TRUE;
		FOR i:= 1 TO config.MAX_STATION BY 1 DO
			IF SC_FTS.STA_FTS[i].cmdStart THEN
				IF fbStation[i].M_Resetting()  THEN
					SC_FTS.STA_FTS[i].stateCurrent := eStationState.IDLE;
					
				ELSE
					SC_FTS.STA_FTS[i].stateCurrent := eStationState.RESETTING;
					IsAllReset := FALSE;
				END_IF
				
				
			ELSE
				IsAllReset := FALSE;
			END_IF
		END_FOR
		IF 	IsAllReset THEN
			iStartingSequence := 55;
			
		END_IF	
	55:
       IsAllReset := TRUE;
		FOR i:= 1 TO config.MAX_STATION BY 1 DO
			IF SC_FTS.STA_FTS[i].cmdStart THEN
				IF  fbQueue[i].M_Resetting()  THEN
					SC_FTS.STA_FTS[i].stateCurrent := eStationState.IDLE;
				ELSE
					SC_FTS.STA_FTS[i].stateCurrent := eStationState.RESETTING;
					IsAllReset := FALSE;
				END_IF
				
				
			ELSE
				IsAllReset := FALSE;
			END_IF
		END_FOR
		IF 	IsAllReset THEN
			iStartingSequence := 60;
			nS1Mode:=1;    
			nS11Mode:=1;
			nAutoStep:=0;
			
			
			
		END_IF	

	
   
	60:
		IsReadyToAutoRun := TRUE;
END_CASE
