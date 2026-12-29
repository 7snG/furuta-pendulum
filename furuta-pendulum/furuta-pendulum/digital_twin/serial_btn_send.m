function y = serial_btn_send(u)
persistent s last_u
if isempty(s)
    s = serialport("COM6", 115200);
    pause(2); % انتظار انتهاء Reset الأردوينو
    last_u = uint8(0);
end
val = uint8(u(1));
if val ~= last_u
    write(s, val, "uint8");
    last_u = val;
end
y = double(val);
end