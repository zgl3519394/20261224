// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Station/M_InitializeReadyList
// === DECLARATION ===
METHOD M_InitializeReadyList
VAR_INPUT
    newList : ARRAY[0..Config.MAX_MOVER] OF INT;
END_VAR
// === IMPLEMENTATION ===
stMoversReadyToLeave.M_CopyList(ListToCopy := newList);
