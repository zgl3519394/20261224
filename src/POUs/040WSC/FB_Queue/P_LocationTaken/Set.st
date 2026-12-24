// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Queue/P_LocationTaken/Set
// === DECLARATION ===
VAR
END_VAR

// === IMPLEMENTATION ===
IF iProcessSequence <= 20 THEN
	iLocationTaken := P_LocationTaken;
end_if
