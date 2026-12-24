// PATH: _root/Device/Plc Logic/Application/Library/POUs/Compat/FB_FTS_Ton
// === DECLARATION ===
FUNCTION_BLOCK FB_FTS_Ton
VAR_INPUT
IN : BOOL;
PT : TIME;
END_VAR
VAR_OUTPUT
Q : BOOL;
ET : TIME;
END_VAR
VAR
fb : Standard.TON;
END_VAR
// === IMPLEMENTATION ===
fb(IN := IN, PT := PT);
Q := fb.Q;
ET := fb.ET;
