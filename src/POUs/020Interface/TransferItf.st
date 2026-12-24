// PATH: _root/Device/Plc Logic/Application/POUs/020Interface/TransferItf
// === DECLARATION ===
PROGRAM TransferItf
VAR
	i:UINT;
	Axis402 : ARRAY[1..Config.MAX_TRANSFER] OF FB_CIA402Axis;
	FTSAxisGetPos : ARRAY[1..Config.MAX_MOVER] OF FTS_NCGenerator;
END_VAR

// === IMPLEMENTATION ===
IF NOT control.SimulationMode THEN
	Axis402[1].fRatio:=3;
	Axis402[1].fEncodePlus:=8388608;
	Axis402[1].fCircleLengh:=32000;
	
	Axis402[2].fRatio:=20;
	Axis402[2].fEncodePlus:=8388608;
	Axis402[2].fCircleLengh:=360000;
	
	FOR i:=1 TO config.MAX_TRANSFER BY 1 DO 
		Axis402[i](BasicControl:= Control.TransferBasicControl[i], 
				vxAxis:= Control.TransferRef[i], 
				BasicStatus :=Control.TransferBasicStatus[i],
				cia402 := Control.TransferCIA402Interface[i]);
				
	           FTSAxisGetPos[i](stAxis := Control.TransferRef[i],fCycleTime :=0.004);
	END_FOR
	
	
ELSE
	FOR i:=1 TO config.MAX_TRANSFER BY 1 DO
		FTSAxisGetPos[i](stAxis := Control.TransferRef[i],fCycleTime :=0.004);	
	END_FOR
END_IF
