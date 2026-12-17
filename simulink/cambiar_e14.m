function r = cambiar_e14(c)
%CAMBIAR_E14  Cambia el auto que esta en Simulink y muestra que valor cambio y en que bloque vive.
%   r = cambiar_e14                                                        vuelve al E14 de hoy, con el pack recien cargado
%   r = cambiar_e14(struct('celda','P50B','paralelo',4))                   cambia las LiPo por Molicel
%   r = cambiar_e14(struct('relacion',4,'tope_kW',40))                     cambia la cadena y limita la potencia
%   Tambien acepta masa [kg, con piloto y pack de hoy], Cl y Cd. El agarre no: en Simulink lo define el archivo del neumatico.
% Antes: iniciar auto. Deja listos los 75 m a fondo: pedal a los 0,5 s. No toca esus_params.m: el cambio dura hasta el siguiente.
% El peso cambia con el pack igual que en endurance_e14. El centro de masa se deja donde esta, porque el pack va en el mismo lugar.
if ~bdIsLoaded('sm_car'), error('clon:auto','Primero corre:  iniciar auto'); end
P0 = esus_params; d = struct('celda','MELASTA','paralelo',1,'relacion',P0.trans.relacion,'tope_kW',80,'masa',P0.auto.masa,'Cl',P0.aero.Cl_abajo,'Cd',P0.aero.Cd); if nargin, f = fieldnames(c); for k = 1:numel(f), d.(f{k}) = c.(f{k}); end, end
Q = celdas_e14; if ~isfield(Q,d.celda), error('clon:celda','Celdas disponibles: %s',strjoin(fieldnames(Q),', ')); end, q = Q.(d.celda); S = P0.bat.serie; n = d.paralelo;
arm = [1.10 1.25]; kg = q.kg*S*n*arm(1+~strcmp(d.celda,'MELASTA')) - Q.MELASTA.kg*100*arm(1);                       % sale el pack LiPo y entra este, con su armado
P = esus_params('trans.relacion',d.relacion,'ctrl.P_tope',d.tope_kW*1e3,'auto.masa',d.masa+kg,'aero.Cl_abajo',d.Cl,'aero.Cd',d.Cd); P.bat.V_max = q.Vmax; P.bat.V_min = q.Vmin+0.2; P.bat.I_pico = min(420,q.I_cont*n); P.bat.R_pack = S/n*q.R(end)+0.04;
aj = ajustes_e14; aj.m_carroceria = aj.m_carroceria+kg+d.masa-P0.auto.masa; V = evalin('base','Vehicle'); if ~isfield(V.Powertrain.Power,'E14'), poner_e14; V = evalin('base','Vehicle'); end, antes = leer(V); poner_e14(struct('v0',0.1,'t_pedal',0.5,'P',P,'aj',aj));
V = poner_pack(evalin('base','Vehicle'),d.celda,S,n,1); Voc = S*q.ocv(end); Vmin = S*P.bat.V_min; V.Powertrain.Power.E14.vcu.P_bms = min(Vmin*(Voc-Vmin)/P.bat.R_pack,P.bat.I_pico*(Voc-P.bat.R_pack*P.bat.I_pico)); assignin('base','Vehicle',V);
L = esus_vuelta(P,esus_motor(P,Voc),esus_pista('aceleracion_75m')); ahora = leer(V); e = 'Power/E14 Emrax Bamocar/';
T = table(antes,ahora,{[e 'Pack 100S1P/Battery'];[e 'Pack 100S1P/Battery'];[e 'Pack 100S1P/Battery'];[e 'VCU E14/Limite del BMS'];[e 'VCU E14/Limite 80 kW'];'Driveline/E14 Cadena Drexler/Cadena 520';'Chassis/Body'},'VariableNames',{'antes','ahora','bloque'}, ...
    'RowNames',{'Voltaje con carga completa [V]','Capacidad [Ah]','Resistencia [mohm]','Limite que pone la bateria [kW]','Limite de potencia [kW]','Relacion de cadena','Masa de la carroceria [kg]'});
r = struct('nombre',sprintf('%s %dS%dP, cadena %g, %g kW',q.nombre,S,n,d.relacion,d.tope_kW),'config',d,'cambios',T,'masa_auto',P.auto.masa,'t75_rapido',L.t,'tfin',0.5+1.1*L.t+0.3,'P',P);
if nargout < 1, disp(T), clear r, end
end
function x = leer(V)
w = V.Powertrain.Power; b = w.Battery; x = [b.vNoLoad.V0.Value(end,1); b.AhTable.Ah.Value(1); 1e3*b.rTerminal.R0.Value(end,1); w.E14.vcu.P_bms/1e3; w.E14.vcu.P_regla/1e3; V.Powertrain.Driveline.E14.G; V.Chassis.Body.m.Value]; x = round(x,2);
end
