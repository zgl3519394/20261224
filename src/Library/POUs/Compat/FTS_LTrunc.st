// PATH: _root/Device/Plc Logic/Application/Library/POUs/Compat/FTS_LTrunc
// === DECLARATION ===
FUNCTION FTS_LTrunc : LREAL
VAR_INPUT
    x : LREAL;
END_VAR
VAR
    signedResult : U_FTS_IEEE754;
    remainder : LREAL;
    result : LREAL;
    unitValue : LREAL;
    i : INT;
END_VAR
// === IMPLEMENTATION ===
// 二进制分解，仅用LREAL运算，不经过DINT/LINT。
IF (x <> x) OR (x = 0.0) OR (ABS(x) >= 4503599627370496.0) THEN
    FTS_LTrunc := x;
    RETURN;
END_IF
remainder := ABS(x);
result := 0.0;
unitValue := 2251799813685248.0;
FOR i := 0 TO 51 DO
    IF remainder >= unitValue THEN
        remainder := remainder - unitValue;
        result := result + unitValue;
    END_IF
    unitValue := unitValue * 0.5;
END_FOR
// 显式保留输入符号位，避免目标编译器将负零归一化。
signedResult.value := x;
signedResult.bits := signedResult.bits AND LWORD#16#8000000000000000;
IF result <> 0.0 THEN
    IF x < 0.0 THEN signedResult.value := -result; ELSE signedResult.value := result; END_IF
END_IF
FTS_LTrunc := signedResult.value;
