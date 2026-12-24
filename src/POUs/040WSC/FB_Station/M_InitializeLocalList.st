// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_Station/M_InitializeLocalList
// === DECLARATION ===
METHOD M_InitializeLocalList
VAR_INPUT
    newList : ARRAY[0..Config.MAX_MOVER] OF INT;
END_VAR
// === IMPLEMENTATION ===
_MoversInLocation.M_CopyList(ListToCopy := newList);
