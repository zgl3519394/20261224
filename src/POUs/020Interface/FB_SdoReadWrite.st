// PATH: _root/Device/Plc Logic/Application/POUs/020Interface/FB_SdoReadWrite
// === DECLARATION ===
FUNCTION_BLOCK FB_SdoReadWrite
VAR_IN_OUT
    Channel : ST_MotorSdoChannel;
    aSlaveAddress : ARRAY[1..1000] OF UINT;
END_VAR
VAR_INPUT
    xEnable : BOOL;
    usiMaster : USINT := 1;
    udiTimeoutMs : UDINT := 1000;
END_VAR
VAR
    i : INT;
    uiNode : UINT;
    fb_read : ARRAY[0..19] OF ETCStack.ETC_CO_SdoRead;
    request_read : ARRAY[0..19] OF ST_MotorSdoRequest;
    step_read : ARRAY[0..19] OF USINT;
    fb_write : ARRAY[0..19] OF ETCStack.ETC_CO_SdoWrite;
    request_write : ARRAY[0..19] OF ST_MotorSdoRequest;
    step_write : ARRAY[0..19] OF USINT;
END_VAR

// === IMPLEMENTATION ===
FOR i := 0 TO 19 DO
    IF Channel.read_buffer[i].index = 0 THEN
        Channel.read_state[i].error_id := 0;
        Channel.read_state[i].state := 0;
        step_read[i] := 0;
    ELSIF step_read[i] = 0 AND xEnable THEN
        request_read[i] := Channel.read_buffer[i];
        IF request_read[i].slave_addr >= 1001 AND request_read[i].slave_addr <= 2000 THEN
            uiNode := request_read[i].slave_addr - 1000;
            IF aSlaveAddress[uiNode] <> 0 THEN
                request_read[i].slave_addr := aSlaveAddress[uiNode];
            END_IF;
        END_IF;
        request_read[i].data := 0;
        IF request_read[i].data_len < 1 OR request_read[i].data_len > 4
            OR request_read[i].subindex > 255 THEN
            Channel.read_state[i].error_id := 16#06070010;
            Channel.read_state[i].state := 32768;
            step_read[i] := 2;
        ELSE
            step_read[i] := 1;
        END_IF;
    END_IF;

    fb_read[i](
        xExecute := step_read[i] = 1,
        xAbort := Channel.read_buffer[i].index = 0,
        usiCom := usiMaster,
        uiDevice := request_read[i].slave_addr,
        wIndex := UINT_TO_WORD(request_read[i].index),
        bySubindex := UINT_TO_BYTE(request_read[i].subindex),
        udiTimeOut := udiTimeoutMs,
        pBuffer := ADR(request_read[i].data),
        szSize := request_read[i].data_len
    );

    IF step_read[i] = 1 THEN
        IF fb_read[i].xError THEN
            Channel.read_state[i].error_id := fb_read[i].udiSdoAbort;
            IF Channel.read_state[i].error_id = 0 THEN
                Channel.read_state[i].error_id := 16#08000000;
            END_IF;
            Channel.read_state[i].state := 32768;
            step_read[i] := 2;
        ELSIF fb_read[i].xDone THEN
            Channel.read_state[i].data := request_read[i].data;
            Channel.read_state[i].error_id := 0;
            Channel.read_state[i].state := 65535;
            step_read[i] := 2;
        END_IF;
    END_IF;

    IF Channel.write_buffer[i].index = 0 THEN
        Channel.write_state[i].error_id := 0;
        Channel.write_state[i].state := 0;
        step_write[i] := 0;
    ELSIF step_write[i] = 0 AND xEnable THEN
        request_write[i] := Channel.write_buffer[i];
        IF request_write[i].slave_addr >= 1001 AND request_write[i].slave_addr <= 2000 THEN
            uiNode := request_write[i].slave_addr - 1000;
            IF aSlaveAddress[uiNode] <> 0 THEN
                request_write[i].slave_addr := aSlaveAddress[uiNode];
            END_IF;
        END_IF;
        IF request_write[i].data_len < 1 OR request_write[i].data_len > 4
            OR request_write[i].subindex > 255 THEN
            Channel.write_state[i].error_id := 16#06070010;
            Channel.write_state[i].state := 32768;
            step_write[i] := 2;
        ELSE
            step_write[i] := 1;
        END_IF;
    END_IF;

    fb_write[i](
        xExecute := step_write[i] = 1,
        xAbort := Channel.write_buffer[i].index = 0,
        usiCom := usiMaster,
        uiDevice := request_write[i].slave_addr,
        wIndex := UINT_TO_WORD(request_write[i].index),
        bySubindex := UINT_TO_BYTE(request_write[i].subindex),
        udiTimeOut := udiTimeoutMs,
        pBuffer := ADR(request_write[i].data),
        szSize := request_write[i].data_len
    );

    IF step_write[i] = 1 THEN
        IF fb_write[i].xError THEN
            Channel.write_state[i].error_id := fb_write[i].udiSdoAbort;
            IF Channel.write_state[i].error_id = 0 THEN
                Channel.write_state[i].error_id := 16#08000000;
            END_IF;
            Channel.write_state[i].state := 32768;
            step_write[i] := 2;
        ELSIF fb_write[i].xDone THEN
            Channel.write_state[i].error_id := 0;
            Channel.write_state[i].state := 65535;
            step_write[i] := 2;
        END_IF;
    END_IF;
END_FOR;

