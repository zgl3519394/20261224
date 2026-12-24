// PATH: _root/Device/Plc Logic/Application/DUTs/FTS_typ/basic_command_typ
// === DECLARATION ===
TYPE basic_command_typ :
STRUCT
	Power : BOOL; (*switch on the controller*)
	Home : BOOL; (*reference the axis*)
	MoveAbsolute : BOOL; (*move to an defined position*)
	MoveAdditive : BOOL; (*move a defiened distance*)
	MoveVelocity : BOOL; (*start a movement with a defiened velocity*)
	Halt : BOOL; (*stop every active movement*)
	Stop : BOOL; (*stop every active movement as long as is set*)
	MoveJogPos : BOOL; (*move in positive direction as long as is set*)
	MoveJogNeg : BOOL; (*move in negative direction as long as is set*)
	ErrorAcknowledge : BOOL; (*reset active errors*)
	DisengageSlave: BOOL;//关闭同步
	StartSlave: BOOL;//激活同步
	MoveAbsoluteCA: BOOL;
	MoveRelativeCA: BOOL;
	AddAxisToGroup: BOOL;
	RemoveAxisFromGroup: BOOL;
	SwitchTorqueMode : BOOL;
	MoveAbsoluteFork : BOOL;
	GearInPos : BOOL;
	ReversingMove : BOOL;
	SwitchRoad : BOOL;//切换当前road
	bNC5 : BOOL;
	bNC6 : BOOL;
	bNC7 : BOOL;
END_STRUCT
END_TYPE

