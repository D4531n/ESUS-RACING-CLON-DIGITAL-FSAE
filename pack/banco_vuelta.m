function r = banco_vuelta(R, tfin)
% Pasa la primera vuelta de un endurance (salida de endurance_e14) por el tren electrico de Simulink: EMRAX, Bamocar y pack.
% El giro lo impone la vuelta y el torque se pide como pedal. Devuelve lo que midio Simulink y lo que decia el calculo por vuelta.
m = 'banco_tren_electrico'; if ~bdIsLoaded(m), load_system(fullfile(fileparts(fileparts(mfilename('fullpath'))),'simulink',[m '.slx'])); end
L = R.traza; t = [0; cumsum(L.dt)]; tm = (t(1:end-1)+t(2:end))/2; if nargin < 2, tfin = t(end); end
tu = (0:0.02:tfin)'; w = interp1(tm,L.w,tu,'linear','extrap'); T = interp1(tm,max(0,L.T),tu,'linear','extrap'); w = max(w,1); T = max(T,0);
V = evalin('base','Vehicle'); V = poner_pack(V,R.celda,R.S,R.P,1); V.Powertrain.Power.E14.vcu.P_regla = R.tope_kW*1e3; V.Powertrain.Power.E14.vcu.P_bms = 1e6; V.Powertrain.Power.E14.motor.w0 = w(1);
assignin('base','Powertrain',V.Powertrain); assignin('base','banco_w',[tu w]); assignin('base','banco_T',[tu T]);
set_param(m,'Solver','ode23t','StopTime',num2str(tfin),'RelTol','1e-4','MaxStep','0.05','SignalLogging','on','SignalLoggingName','lg','ReturnWorkspaceOutputs','on'); x0 = tic; s = sim(m); r.reloj = toc(x0); O = s.lg.get('OutP').Values;
g = @(q) deal(q.Time,squeeze(q.Data)); [tb,v] = g(O.Battery.v); [~,p] = g(O.Battery.Power); [tmn,Tm] = g(O.MotorL2.trq); v = v(:); p = p(:); Tm = Tm(:); n = tb > 0.05 & v > 1; tb = tb(n); v = v(n); p = p(n); i = p./v;
r.t = tb; r.v = v; r.i = i; r.T = Tm; r.tT = tmn; r.kWh_barra = trapz(tb,p)/3.6e6; r.Ah = trapz(tb,i)/3600; r.Vmin = min(v); r.Amax = max(i); r.kWmax = max(p)/1e3; r.Aef = sqrt(trapz(tb,i.^2)/tb(end));
k = tm <= tfin; V0 = R.tabla.V(1); r.papel = struct('kWh_barra',sum(L.Pdc(k).*L.dt(k))/3.6e6,'Ah',sum(L.Pbat(k)/V0.*L.dt(k))/3600,'Amax',max(L.Pbat)/V0,'kWmax',max(L.Pdc)/1e3); r.pasos = numel(tb);
kk = tmn <= tu(end); r.trabajo_motor = trapz(tmn(kk),Tm(kk).*interp1(tu,w,tmn(kk)))/3.6e6; r.papel.trabajo_motor = sum(L.T(k).*L.w(k).*L.dt(k))/3.6e6;
end
