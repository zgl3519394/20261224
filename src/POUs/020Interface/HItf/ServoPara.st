// PATH: _root/Device/Plc Logic/Application/POUs/020Interface/HItf/ServoPara
// === IMPLEMENTATION ===
FOR i := 0 TO MAX_SDO_BUFFER - 1 DO
    hmiSdoChannel.read_buffer[i] := HMISdo.sdo_read_buffer[i];
    hmiSdoChannel.write_buffer[i] := HMISdo.sdo_write_buffer[i];
END_FOR;

fbHmiSdo(Channel := hmiSdoChannel,
    aSlaveAddress := SdoRW.aMotorSdoSlaveAddress,
    xEnable := xEnableHmiSdo,
    usiMaster := SdoRW.usiMotorSdoMaster);

FOR i := 0 TO MAX_SDO_BUFFER - 1 DO
    HMISdo.sdo_read_state[i] := hmiSdoChannel.read_state[i];
    HMISdo.sdo_write_state[i] := hmiSdoChannel.write_state[i];
END_FOR;
