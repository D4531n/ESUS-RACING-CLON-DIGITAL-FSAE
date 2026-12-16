function [r, d] = esus_pruebas(P, modo, M)
%ESUS_PRUEBAS  Las cuatro pruebas dinamicas con un juego de datos. r = numeros, d = trazas.
if nargin < 2, modo = 'esus'; end
if nargin < 3, M = esus_motor(P); end
persistent pst
if isempty(pst)
    for c = {'aceleracion_75m','skidpad_una_vuelta','autocross_brasil_2019','endurance_michigan_2019'}, pst.(c{1}) = esus_pista(c{1}); end
end
v0 = 0.01; if strcmp(modo,'optimumlap'), v0 = 100*pi/30/P.trans.relacion*P.rueda.radio; end   % su tabla de torque parte a 100 rpm
d.acel = esus_vuelta(P,M,pst.aceleracion_75m,'modo',modo,'v0',v0);
d.skid = esus_vuelta(P,M,pst.skidpad_una_vuelta,'modo',modo,'cerrada',true);
d.auto = esus_vuelta(P,M,pst.autocross_brasil_2019,'modo',modo,'v0',v0);
d.endu = esus_vuelta(P,M,pst.endurance_michigan_2019,'modo',modo,'cerrada',true);
km = P.regla.L_endurance/1e3;
r = struct('t75',d.acel.t,'t_skid',d.skid.t,'t_auto',d.auto.t,'t_endu',d.endu.t,'kWh_22km',d.endu.kWh_km*km, ...
    'Irms_endu',d.endu.I_rms,'vmax_endu',max(d.endu.v)*3.6,'v75',d.acel.v(end)*3.6,'Tmax',M.Tmax(1),'Pmec_kW',M.Pmec/1e3,'fondo',d.endu.frac_fondo);
end
