// PATH: _root/Device/Plc Logic/Application/POUs/020Interface/HItf/ManualCommand
// === IMPLEMENTATION ===
CASE config.LineType OF 
	1://直线轨道
		//绝对运动指令
		IF HMIcmd.move_absolute THEN
			Control.BasicControl[HMIPara.control_moverID].Command.MoveAbsolute := TRUE;
			HMIcmd.move_absolute := FALSE;
		END_IF
		//相对运动指令
		IF HMIcmd.move_additive THEN
			Control.BasicControl[HMIPara.control_moverID].Command.MoveAdditive := TRUE;
			HMIcmd.move_additive := FALSE;
		END_IF
		
		IF HMIcmd.move_halt THEN
			Control.BasicControl[HMIPara.control_moverID].Command.Halt := TRUE;
			HMIcmd.move_halt := FALSE;
		END_IF
		//点动指令
		IF (HMIcmd.move_jogneg) THEN
			Control.BasicControl[HMIPara.control_moverID].Command.MoveJogNeg := HMIcmd.move_jogneg;
		ELSE
			Control.BasicControl[HMIPara.control_moverID].Command.MoveJogNeg := FALSE;
		END_IF
		
		IF (HMIcmd.move_jogPos) THEN
			Control.BasicControl[HMIPara.control_moverID].Command.MoveJogPos := HMIcmd.move_jogPos;
		ELSE
			Control.BasicControl[HMIPara.control_moverID].Command.MoveJogPos := FALSE;
		END_IF
		//停止指令
		Control.BasicControl[HMIPara.control_moverID].Command.Stop := HMIcmd.move_stop;
		//连续运动指令
		IF HMIcmd.move_velocity THEN
			Control.BasicControl[HMIPara.control_moverID].Command.MoveVelocity := TRUE;
			HMIcmd.move_velocity := FALSE;
		END_IF
		
		IF HMIPara.acceleration > 0 THEN
			Control.BasicControl[HMIPara.control_moverID].Para.Acceleration := HMIPara.acceleration;
		ELSE
			Control.BasicControl[HMIPara.control_moverID].Para.Acceleration := 10000000;
		END_IF
		
		IF HMIPara.deceleration > 0 THEN
			Control.BasicControl[HMIPara.control_moverID].Para.Deceleration := HMIPara.deceleration;
		ELSE
			Control.BasicControl[HMIPara.control_moverID].Para.Deceleration := 10000000;
		END_IF
		
		Control.BasicControl[HMIPara.control_moverID].Para.Distance := HMIPara.distance;
		
		IF HMIPara.halt_dec > 0 THEN
			Control.BasicControl[HMIPara.control_moverID].Para.HaltDec := HMIPara.halt_dec;
		ELSE
			Control.BasicControl[HMIPara.control_moverID].Para.HaltDec := 10000000;
		END_IF
		
		
		IF HMIPara.jogVelocity > 0 THEN
			Control.BasicControl[HMIPara.control_moverID].Para.JogVelocity := HMIPara.jogVelocity;
		ELSE
			Control.BasicControl[HMIPara.control_moverID].Para.JogVelocity := 100000;
		END_IF
		
		IF HMIPara.postion > 0 THEN
			Control.BasicControl[HMIPara.control_moverID].Para.Postion := HMIPara.postion;
		ELSE
			Control.BasicControl[HMIPara.control_moverID].Para.Postion := 0;
		END_IF
		
		IF HMIPara.stop_dec > 0 THEN
			Control.BasicControl[HMIPara.control_moverID].Para.StopDec := HMIPara.stop_dec;
		ELSE
			Control.BasicControl[HMIPara.control_moverID].Para.StopDec := 10000000;
		END_IF
		
		IF HMIPara.velocity > 0 THEN
			Control.BasicControl[HMIPara.control_moverID].Para.Velocity := HMIPara.velocity;
		ELSE
			Control.BasicControl[HMIPara.control_moverID].Para.Velocity := 100000;
		END_IF
		

		
	
	2://环形轨道
		IF HMIcmd.move_absolute THEN
			Control.BasicControl[HMIPara.control_moverID].Command.MoveAbsolute := TRUE;
			HMIcmd.move_absolute := FALSE;
		END_IF
		
		IF HMIcmd.move_additive THEN
			Control.BasicControl[HMIPara.control_moverID].Command.MoveAdditive := TRUE;
			HMIcmd.move_additive := FALSE;
		END_IF
		
		IF HMIcmd.move_halt THEN
			Control.BasicControl[HMIPara.control_moverID].Command.Halt := TRUE;
			HMIcmd.move_halt := FALSE;
		END_IF
		
		
		
		IF (HMIcmd.move_jogneg) THEN
			Control.BasicControl[HMIPara.control_moverID].Command.MoveJogNeg := TRUE;
		ELSE
			
			Control.BasicControl[HMIPara.control_moverID].Command.MoveJogNeg := FALSE;
		END_IF
		
		IF (HMIcmd.move_jogPos) THEN
			Control.BasicControl[HMIPara.control_moverID].Command.MoveJogPos := TRUE;
		ELSE
			
			Control.BasicControl[HMIPara.control_moverID].Command.MoveJogPos := FALSE;
		END_IF
		
		Control.BasicControl[HMIPara.control_moverID].Command.Stop := HMIcmd.move_stop;
		
		IF HMIcmd.move_velocity THEN
			Control.BasicControl[HMIPara.control_moverID].Command.MoveVelocity := TRUE;
			HMIcmd.move_velocity := FALSE;
		END_IF

		IF HMIPara.acceleration > 0 THEN
			Control.BasicControl[HMIPara.control_moverID].Para.Acceleration := HMIPara.acceleration;
		ELSE
			Control.BasicControl[HMIPara.control_moverID].Para.Acceleration := 10000000;
		END_IF
		
		IF HMIPara.deceleration > 0 THEN
			Control.BasicControl[HMIPara.control_moverID].Para.Deceleration := HMIPara.deceleration;
		ELSE
			Control.BasicControl[HMIPara.control_moverID].Para.Deceleration := 10000000;
		END_IF
		
		Control.BasicControl[HMIPara.control_moverID].Para.Distance := HMIPara.distance;
		
		IF HMIPara.halt_dec > 0 THEN
			Control.BasicControl[HMIPara.control_moverID].Para.HaltDec := HMIPara.halt_dec;
		ELSE
			Control.BasicControl[HMIPara.control_moverID].Para.HaltDec := 10000000;
		END_IF
		
		
		IF HMIPara.jogVelocity > 0 THEN
			Control.BasicControl[HMIPara.control_moverID].Para.JogVelocity := HMIPara.jogVelocity;
		ELSE
			Control.BasicControl[HMIPara.control_moverID].Para.JogVelocity := 100000;
		END_IF
		
		IF HMIPara.postion > 0 THEN
			Control.BasicControl[HMIPara.control_moverID].Para.Postion := HMIPara.postion;
		ELSE
			Control.BasicControl[HMIPara.control_moverID].Para.Postion := 0;
		END_IF
		
		IF HMIPara.stop_dec > 0 THEN
			Control.BasicControl[HMIPara.control_moverID].Para.StopDec := HMIPara.stop_dec;
		ELSE
			Control.BasicControl[HMIPara.control_moverID].Para.StopDec := 10000000;
		END_IF
		
		IF HMIPara.velocity > 0 THEN
			Control.BasicControl[HMIPara.control_moverID].Para.Velocity := HMIPara.velocity;
		ELSE
			Control.BasicControl[HMIPara.control_moverID].Para.Velocity := 100000;
		END_IF
		

END_CASE
