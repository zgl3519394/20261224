// PATH: _root/Device/Plc Logic/Application/DUTs/WSC_typ/eStationState
// === DECLARATION ===
{attribute 'qualified_only'}
{attribute 'strict'}
TYPE eStationState :
(
	UNDEFINED				:=0, 
	STOPPING	 			:=10, 
	STOPPED 				:=11,
	STARTING 				:=20, 
	IDLE 					:=21,
	EXECUTE 				:=22, 
	ABORTING 				:=30,
	ABORTED 				:=31, 
	HOLDING 				:=40, 
	HELD 					:=41,  
	CLEARING 				:=50,
	RESETTING 				:=51, 
	COMPLETING 				:=60, 
	COMPLETE	 			:=61 
);
END_TYPE

