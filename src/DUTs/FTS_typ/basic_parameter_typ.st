// PATH: _root/Device/Plc Logic/Application/DUTs/FTS_typ/basic_parameter_typ
// === DECLARATION ===
TYPE basic_parameter_typ :
STRUCT
	Velocity : LREAL; (*velocity for MoveVelocity-Command*)
	Acceleration : LREAL; (*acceleration for commanded movements*)
	Deceleration : LREAL; (*deceleration for commanded movements*)
	Jerk : LREAL;(* +152 加加速度上限 *)
	JogVelocity : LREAL; (*velocity for jogging movement*)
	HaltDec : LREAL;//用于安全停机的减速度
	StopDec : LREAL;//用于安全停机的减速度
	HomePosition : LREAL;
	Postion : LREAL;
	Gap : LREAL;
	Distance : LREAL;
	Direction : LREAL;//当前运动方向
	Toqrque :LREAL;
	MasterID : LREAL;//主动子的ID号
	RoadStartPos1 : LREAL;
	RoadEndPos1 : LREAL;
	RoadStartPos2 : LREAL;
	RoadEndPos2 : LREAL;
	RoadID1 : UINT;
	RoadID2 : UINT;
	SimuRoadID : UINT;//仿真模式下用的回零位置
	IdleTime : UINT;//往复运动的中间等待时间
	SwPosLimit : DINT;
	SwNegLimit : DINT;
    MaxRollbackDistance : LREAL;(* +160 最大回退距离 *)
    TrajectoryType : BYTE;(* +168 0=梯形 1=S 型 *)
    Reserved168 : BYTE;(* +169 *)
    Reserved170 : ARRAY[1..6] OF BYTE;(* +170..175 *)
END_STRUCT
END_TYPE

