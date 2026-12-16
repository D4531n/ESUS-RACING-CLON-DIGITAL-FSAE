function info = ocho_e14(v, op)
% Skidpad oficial (dos circulos, carril de 3 m entre radios 7,625 y 10,625 m, centros a 18,25 m) con piloto: dos vueltas a la derecha y dos a la izquierda a velocidad v [m/s].
% Se cronometra la segunda de cada lado. op.radio: por donde pasa el centro del auto; op.aj y op.P como en poner_e14.
if nargin < 2, op = struct; end
P = esus_params; d = struct('radio',9.125,'aj',ajustes_e14,'P',P,'entrada',14,'vueltas',2,'K',2,'Kv',0.6,'piloto',[4.36 -0.0055 1 0.15]); f = fieldnames(op); for k = 1:numel(f), d.(f{k}) = op.(f{k}); end
m = 'sm_car'; P = d.P; R = d.radio; evalin('base','Vehicle_data_dwpushrod;'); sm_car_config_maneuver(m,'Skidpad');
V = datos_auto_e14(evalin('base','Vehicle'),P,d.aj); r = P.rueda.radio; V.Powertrain.Power.E14.motor.w0 = P.trans.relacion*v/r; assignin('base','Vehicle',V);
% trayectoria cada 0,25 m: curvatura con transicion de 2 m, integrada. Los circulos se cierran solos porque el giro total es multiplo de vuelta completa
ds = 0.25; L = 2*pi*R*d.vueltas; s = (0:ds:d.entrada+2*L+14)'; k = zeros(size(s)); k(s >= d.entrada & s < d.entrada+L) = -1/R; k(s >= d.entrada+L & s < d.entrada+2*L) = 1/R; k = movmean(k,9);
yaw = [0; cumsum((k(1:end-1)+k(2:end))/2*ds)]; x = [0; cumsum(cos((yaw(1:end-1)+yaw(2:end))/2)*ds)]-d.entrada; y = [0; cumsum(sin((yaw(1:end-1)+yaw(2:end))/2)*ds)];
M = evalin('base','Maneuver'); T = M.Trajectory; T.x.Value = x'; T.y.Value = y'; T.z.Value = 0*x'; T.aYaw.Value = yaw'; T.xTrajectory.Value = s'; T.vx.Value = v*ones(1,numel(s)); M.Trajectory = T; M.xMax.Value = s(end)-12; M.vGain.Value = 1; M.vMinTarget.Value = min(5,v); M.xMaxLat.Value = 3; assignin('base','Maneuver',M);
I = evalin('base','Init'); I.Chassis.vChassis.Value = [v 0 0]; I.Chassis.sChassis.Value = [x(1) 0 0]; I.Chassis.aChassis.Value = [0 0 0]; for a = {'Axle1','Axle2'}, I.(a{1}).nWheel.Value = [v/r v/r r]; end, assignin('base','Init',I);
K = evalin('base','Control'); T0 = max(V.Powertrain.Power.E14.tabla.Tm(:)); K.Default.maxTrqRequest = T0; K.Default.pcnt_torque_on_f = 0; assignin('base','Control',K);
D = evalin('base','DDatabase.Skidpad.FSAE_Achilles'); D.Long.mVehicle.Value = P.auto.masa; D.Long.FTractive.Value = T0*P.trans.relacion*P.trans.eficiencia/r; D.Long.Kp.Value = d.Kv;
D.Lateral.xWheelbase.Value = P.auto.batalla; D.Lateral.aMaxSteer.Value = 110; D.Lateral.Stanley.NForward.Value = d.K; D.Lateral.E14 = d.piloto; assignin('base','Driver',D);
set_param([m '/Controller/Default/Power Control'],'trq_rate_up','5000'); sm_car_config_vehicle(m,false);
info = struct('s',s,'x',x,'y',y,'R',R,'L1',d.entrada+[L/2 L],'L2',d.entrada+L+[L/2 L],'largo',s(end),'v',v);
end
