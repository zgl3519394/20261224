// PATH: _root/Device/Plc Logic/Application/Library/POUs/Compat/FTS_ModAbs
// === DECLARATION ===
FUNCTION FTS_ModAbs : LREAL
VAR_INPUT
    x : LREAL;
    modulus : LREAL;
END_VAR
VAR
    remainder : LREAL;
    unitValue : LREAL;
    nanValue : U_FTS_IEEE754;
END_VAR
// === IMPLEMENTATION ===
// 合同：有限x、有限且严格正的模数；域外显式返回quiet NaN。
IF (x <> x) OR (modulus <> modulus) OR
   (ABS(x) > 1.7976931348623157E308) OR
   (modulus > 1.7976931348623157E308) OR (modulus <= 0.0) THEN
    nanValue.bits := LWORD#16#7FF8000000000000;
    FTS_ModAbs := nanValue.value;
    RETURN;
END_IF
remainder := ABS(x);
unitValue := modulus;
// 先除2再比较，避免缩放中间值溢出。
WHILE unitValue <= remainder * 0.5 DO
    unitValue := unitValue * 2.0;
END_WHILE
WHILE unitValue >= modulus DO
    IF remainder >= unitValue THEN remainder := remainder - unitValue; END_IF
    IF unitValue = modulus THEN EXIT; END_IF
    unitValue := unitValue * 0.5;
END_WHILE
IF (x < 0.0) AND (remainder <> 0.0) THEN remainder := modulus - remainder; END_IF
// 负数极小余数的补模可能舍入为模数；映回0，保持半开区间。
IF remainder >= modulus THEN remainder := 0.0; END_IF
FTS_ModAbs := remainder + 0.0;
