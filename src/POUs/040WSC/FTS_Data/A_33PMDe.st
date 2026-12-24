// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FTS_Data/A_33PMDe
// === DECLARATION ===
METHOD A_33PMDe : BOOL
VAR_INPUT
END_VAR

// === IMPLEMENTATION ===
// ==================== 1. 各工位物理坐标（单位：μm，即 1000 = 1 mm） ====================
// 工位 1（双停靠点）
ActStationConfigration[1].PositionStart := 8244000;
ActStationConfigration[1].PositionsPara[1].Data := 8464000;  ActStationConfigration[1].PositionsPara[1].Valid := TRUE;
ActStationConfigration[1].PositionsPara[2].Data := 8964000;  ActStationConfigration[1].PositionsPara[2].Valid := TRUE;
ActStationConfigration[1].PositionEnd   := 9184000;

// 工位 2（整体 +110 mm 偏移）
ActStationConfigration[2].PositionStart := 10036000; // 9926000 + 110000
ActStationConfigration[2].PositionsPara[1].Data := 10486000; ActStationConfigration[2].PositionsPara[1].Valid := TRUE;
ActStationConfigration[2].PositionEnd   := 10706000;

// 工位 3 ~ 9（单停靠点）
ActStationConfigration[3].PositionStart := 200000;   ActStationConfigration[3].PositionsPara[1].Data := 675000;   ActStationConfigration[3].PositionsPara[1].Valid := TRUE; ActStationConfigration[3].PositionEnd := 845000;
ActStationConfigration[4].PositionStart := 865000;   ActStationConfigration[4].PositionsPara[1].Data := 1135000;  ActStationConfigration[4].PositionsPara[1].Valid := TRUE; ActStationConfigration[4].PositionEnd := 1355000;
ActStationConfigration[5].PositionStart := 1465000;  ActStationConfigration[5].PositionsPara[1].Data := 1785000;  ActStationConfigration[5].PositionsPara[1].Valid := TRUE; ActStationConfigration[5].PositionEnd := 1900000;
ActStationConfigration[6].PositionStart := 1925000;  ActStationConfigration[6].PositionsPara[1].Data := 2245000;  ActStationConfigration[6].PositionsPara[1].Valid := TRUE; ActStationConfigration[6].PositionEnd := 2465000;
ActStationConfigration[7].PositionStart := 2800000;  ActStationConfigration[7].PositionsPara[1].Data := 3145000;  ActStationConfigration[7].PositionsPara[1].Valid := TRUE; ActStationConfigration[7].PositionEnd := 3800000;
ActStationConfigration[8].PositionStart := 4292000;  ActStationConfigration[8].PositionsPara[1].Data := 4742000;  ActStationConfigration[8].PositionsPara[1].Valid := TRUE; ActStationConfigration[8].PositionEnd := 4962000;
ActStationConfigration[9].PositionStart := 5372000;  ActStationConfigration[9].PositionsPara[1].Data := 5592000;  ActStationConfigration[9].PositionsPara[1].Valid := TRUE; ActStationConfigration[9].PositionEnd := 5812000;

// 工位 10（双停靠点）
ActStationConfigration[10].PositionStart := 6414000;
ActStationConfigration[10].PositionsPara[1].Data := 6584000; ActStationConfigration[10].PositionsPara[1].Valid := TRUE;
ActStationConfigration[10].PositionsPara[2].Data := 7084000; ActStationConfigration[10].PositionsPara[2].Valid := TRUE;
ActStationConfigration[10].PositionEnd   := 7304000;

// ==================== 2. 通用默认值 + 特殊工位差异 ====================
FOR i := 1 TO config.MAX_STATION BY 1 DO
    // --- 工位默认参数 ---
    ActStationConfigration[i].Road_ID      := 1;
    ActStationConfigration[i].Road_Length  := 11280000;              // 轨道总长 11.28 m
    ActStationConfigration[i].StationMode  := eStationMode.STATION_MODE_POS;
    ActStationConfigration[i].NumPositions := 1;                     // 默认 1 个停靠点
    ActStationConfigration[i].Gap          := 320000;                // 默认车距 320 mm
    ActStationConfigration[i].Velo         := 500000;                // 速度 500 mm/s
    ActStationConfigration[i].Velo_area    := 500000;
    ActStationConfigration[i].Acc          := 10000000;              // 默认加减速 10 m/s²
    ActStationConfigration[i].Dec          := 10000000;
    ActStationConfigration[i].Jerk         := 100000000;             // 加加速度 100 m/s³

    // --- 排队区默认参数 ---
    ActQueueConfigration[i].StationMode := eStationMode.QUEUE_MODE;
    ActQueueConfigration[i].Pos         := ActStationConfigration[i].PositionStart;
    ActQueueConfigration[i].nNumMovers  := UINT_TO_INT(config.MAX_MOVER);
    ActQueueConfigration[i].Gap         := 320000;
    ActQueueConfigration[i].Velo        := 500000;
    ActQueueConfigration[i].Velo_area   := 500000;
    ActQueueConfigration[i].Acc         := 10000000;
    ActQueueConfigration[i].Dec         := 10000000;
    ActQueueConfigration[i].Jerk        := 100000000;

    // --- 特殊工位覆盖（所有区别都在这里） ---
    CASE i OF
        1:  // 双位，弯道/低加减速区
            ActStationConfigration[i].NumPositions := 2;
            ActStationConfigration[i].Acc := 5000000;  ActStationConfigration[i].Dec := 5000000;
            ActQueueConfigration[i].Acc   := 5000000;  ActQueueConfigration[i].Dec   := 5000000;

        2:  // 弯道区：大车距(418mm)、低加减速、队列最多排2台
            ActStationConfigration[i].Gap := 418000;
            ActStationConfigration[i].Acc := 5000000;  ActStationConfigration[i].Dec := 5000000;
            ActQueueConfigration[i].Gap   := 418000;
            ActQueueConfigration[i].nNumMovers := 2;
            ActQueueConfigration[i].Acc   := 5000000;  ActQueueConfigration[i].Dec   := 5000000;

        3:  // 刚出弯道：队列大车距(388mm)、队列最多排1台、队列低加减速
            ActQueueConfigration[i].Gap        := 388000;
            ActQueueConfigration[i].nNumMovers := 1;
            ActQueueConfigration[i].Acc := 5000000;    ActQueueConfigration[i].Dec := 5000000;

        8:  // 工位车距378mm、队列车距388mm、排队点提前到 4045mm
            ActStationConfigration[i].Gap := 378000;
            ActQueueConfigration[i].Gap   := 388000;
            ActQueueConfigration[i].Pos   := 4045000;  // 3745000 + 300000

        9:  // 弯道侧：车距388mm、低加减速（WSC里当前已禁用）
            ActStationConfigration[i].Gap := 388000;
            ActStationConfigration[i].Acc := 5000000;  ActStationConfigration[i].Dec := 5000000;
            ActQueueConfigration[i].Gap   := 388000;
            ActQueueConfigration[i].Acc   := 5000000;  ActQueueConfigration[i].Dec   := 5000000;

        10: // 双位、低加减速、队列超大车距(438mm)
            ActStationConfigration[i].NumPositions := 2;
            ActStationConfigration[i].Acc := 5000000;  ActStationConfigration[i].Dec := 5000000;
            ActQueueConfigration[i].Gap   := 438000;
            ActQueueConfigration[i].Acc   := 5000000;  ActQueueConfigration[i].Dec   := 5000000;
    END_CASE
END_FOR


