// PATH: _root/Device/Plc Logic/Application/POUs/020Interface/SdoRW
// === DECLARATION ===
PROGRAM SdoRW
VAR
    fbSdoReadWrite : FB_SdoReadWrite;
    xEnableMotorSdo : BOOL := TRUE;
    usiMotorSdoMaster : USINT := 1;
    xChannelSizeOk : BOOL;
    aMotorSdoSlaveAddress : ARRAY[1..1000] OF UINT;
END_VAR
// === IMPLEMENTATION ===
xChannelSizeOk := SIZEOF(GVL_FTS_Sdo.SDOChannel) = 960;
fbSdoReadWrite(Channel := GVL_FTS_Sdo.SDOChannel,
    aSlaveAddress := aMotorSdoSlaveAddress,
    xEnable := xEnableMotorSdo AND xChannelSizeOk,
    usiMaster := usiMotorSdoMaster);
