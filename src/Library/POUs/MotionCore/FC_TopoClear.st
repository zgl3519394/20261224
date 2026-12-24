// PATH: _root/Device/Plc Logic/Application/Library/POUs/MotionCore/FC_TopoClear
// === DECLARATION ===
// 清空全局拓扑表（重新读取 JSON 之前调用；所有动子应处于静止）
FUNCTION FC_TopoClear : BOOL

// === IMPLEMENTATION ===
GVL_Motion.nTopoCount := 0;
FC_TopoClear := TRUE;
