// PATH: _root/Device/Plc Logic/Application/Library/DUTs/Axis/ST_DynamicDefaultAxis
// === DECLARATION ===
TYPE ST_DynamicDefaultAxis :
STRUCT
	///um/s
	fDefaultVelocity: LREAL := 100000;
	/// um/s*s
	fDefaultAccelaration: LREAL := 5000000;
	/// um/s*s
	fDefaultDeceleration: LREAL := 5000000;
	fDefaultJerk: LREAL := 50000000;
	///um/s
	fMaxVelocity: LREAL := 5000000;
	/// um/s*s
	fMaxAccelaration: LREAL := 20000000;
	/// um/s*s
	fMaxDeceleration: LREAL := 20000000;
	fMaxJerk: LREAL := 200000000;
END_STRUCT
END_TYPE

