function g = giro_e14(d)
% Magnitudes de una curva: velocidad, aceleracion lateral en g, radio, y lo que aporta cada eje.
t = d.t; v = hypot(d.vx,d.vy); w = gradient(unwrap(atan2(d.vy,d.vx)),t); f = max(1,round(0.1/median(diff(t)))); w = movmean(w,f,'SamplePoints',t*0+(1:numel(t))');
g = struct('t',t,'v',v,'ay',v.*w/9.80665,'R',v./w,'guinada',d.nYaw,'ay_sensor',d.gy);
end
