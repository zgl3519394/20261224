// PATH: _root/Device/Plc Logic/Application/Library/DUTs/CAM/E_StartMode
// === DECLARATION ===
{attribute 'qualified_only' := ''}
{attribute 'strict' := ''}
TYPE E_StartMode :
(
	/// cam table is absolute for master and slave 
	MC_STARTMODE_ABSOLUTE := 1,
	/// cam table is relative for master and slave 
	MC_STARTMODE_RELATIVE := 2,
	/// cam table is absolute for master and relative for slave 
	MC_STARTMODE_MASTERABS_SLAVEREL := 3,
	/// cam table is relative for master and absolute for slave 
	MC_STARTMODE_MASTERREL_SLAVEABS := 4,
	///正向切坡切入
	MC_RAMPIN := 5,
	///正向切坡切入
	MC_RAMPIN_POS := 6,
	///反向斜坡切入
	MC_RAMPIN_NEG := 7
);
END_TYPE

