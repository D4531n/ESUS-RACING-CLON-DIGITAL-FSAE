function o = medir_ocho(d, i)
% Cronometra la segunda vuelta de cada lado y mide cuanto se sale el auto de la linea.
s = cumtrapz(d.t,hypot(d.vx,d.vy)); e = zeros(size(d.t)); a = zeros(size(d.t)); n = numel(i.s); k0 = 1; q = zeros(size(d.t));
for j = 1:numel(d.t), w = max(1,k0-20):min(n,k0+60); [e(j),b] = min(hypot(i.x(w)-d.x(j),i.y(w)-d.y(j))); k0 = w(b); q(j) = i.s(k0); end
[uq,u] = unique(cummax(q)); T = @(L) interp1(uq,d.t(u),L); g = giro_e14(d); C = d.Chassis;
in = @(L) d.t >= T(L(1)) & d.t <= T(L(2)); o.t_der = diff(T(i.L1)); o.t_izq = diff(T(i.L2)); o.vuelta = (o.t_der+o.t_izq)/2; z = in(i.L1)|in(i.L2);
o.desvio_max = max(e(z)); o.termina = q(end) > i.L2(2); o.ay_media = mean(abs(g.ay(z))); o.v_media = mean(g.v(z)); o.roll_deg = 57.2958*max(abs(d.aRoll(z))); o.volante_deg = 57.2958*max(abs(C.SuspA1_Steer_aWheel(z))); o.recorrido = s(end); o.avance = q(end);
end
