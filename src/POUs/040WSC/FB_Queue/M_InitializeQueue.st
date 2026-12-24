// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Queue/M_InitializeQueue
// === DECLARATION ===
METHOD M_InitializeQueue 
VAR_INPUT
	newList: ARRAY[0..config.MAX_MOVER] OF INT;
END_VAR

// === IMPLEMENTATION ===
stMoversReadyToLeave.M_CopyList(ListToCopy := newList );  
