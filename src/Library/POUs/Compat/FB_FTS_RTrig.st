// PATH: _root/Device/Plc Logic/Application/Library/POUs/Compat/FB_FTS_RTrig
// === DECLARATION ===
FUNCTION_BLOCK FB_FTS_RTrig
VAR_INPUT
CLK : BOOL;
END_VAR
VAR_OUTPUT
Q : BOOL;
END_VAR
VAR
fb : Standard.R_TRIG;
END_VAR
// === IMPLEMENTATION ===
fb(CLK := CLK);
Q := fb.Q;
