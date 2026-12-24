// PATH: _root/Device/Plc Logic/Application/Library/DUTs/CAM/E_MotionPointType
// === DECLARATION ===
{attribute 'qualified_only' := ''}
{attribute 'strict' := ''}
TYPE E_MotionPointType :
(
	/// Ignore point 
	MOTIONPOINTTYPE_IGNORE,
	/// Restpoint – Rastpunkt 
	MOTIONPOINTTYPE_REST := 16#1,
	/// Velocity Point - Geschwindigkeitspunkt 
	MOTIONPOINTTYPE_VELOCITY := 16#2,
	/// Turn Point - Umkehrpunkt 
	MOTIONPOINTTYPE_TURN := 16#4,
	/// Motion Point - Bewegungspunkt 
	MOTIONPOINTTYPE_MOTION := 16#8,
	/// Addieren von Segmenten 
	MOTIONPOINTTYPE_ADD := 16#F00,
	/// 1: activation point 
	MOTIONPOINTTYPE_ACTIVATION := 16#2000
);
END_TYPE

