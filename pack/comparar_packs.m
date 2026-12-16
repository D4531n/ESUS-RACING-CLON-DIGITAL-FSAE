function T = comparar_packs()
% Compara armados de pack en 22 km: a fondo (hasta donde llega) y con el tope de potencia que termina dejando 10 % de carga. Guarda pack/comparacion.mat y .csv
L = {'MELASTA',100,1;'P50B',100,3;'P50B',100,4;'P50B',114,4;'P50B',100,5;'P50B',140,3;'P50B',140,4;'P45B',100,4;'P45B',114,4;'P45B',100,5};
Q = celdas_e14; F = []; A = cell(size(L,1),2); ac = esus_pista('aceleracion_75m',0.1);
for k = 1:size(L,1)
    [c,S,P] = L{k,:}; q = Q.(c); [r,a] = ajusta_tope(c,S,P); A(k,:) = {a,r};
    Pa = a.P_auto; Pa.bat.R_pack = S/P*q.R(end)+0.04; M = esus_motor(Pa,S*q.ocv(end)); ac1 = esus_vuelta(Pa,M,ac,'v0',0.01);
    Pa.bat.R_pack = S/P*interp1(q.z,q.R,0.3)+0.04; M3 = esus_motor(Pa,S*interp1(q.z,q.ocv,0.3));
    sm = min([28 floor(120/q.Vmax) floor(6e6/3600/(q.Ah_tip*P*q.Vmax)) floor(12/(q.kg*P*1.25))]);
    x.pack = sprintf('%s %dS%dP',c,S,P); x.celdas = S*P; x.kg = a.kg_celdas; x.kWh = a.kWh_pack; x.Vmax = a.Vmax; x.masa = a.masa_auto; x.km_a_fondo = a.km; x.kWh_vuelta = a.tabla.kWh(1); x.s_vuelta = a.tabla.t_s(1);
    x.tope_kW = r.tope_kW; x.t_min = r.t_min; x.kWh_22 = r.kWh; x.s_con_tope = r.tabla.t_s(1); x.kWh_vuelta_tope = r.tabla.kWh(1); x.A_max = max(r.tabla.A_max); x.A_celda_ef = max(r.tabla.A_ef)/P; x.A_celda_max = max(r.tabla.A_max)/P; x.dT = r.dT;
    x.t75 = ac1.t; x.kW_lleno = M.Pmec/1e3; x.kW_30 = M3.Pmec/1e3; x.S_modulo = sm; x.modulos = ceil(S/sm); F = [F; x]; %#ok
end
for k = 1:numel(A), A{k}.mapas = []; end                          % los mapas del motor se recalculan en milisegundos: no se guardan
T = struct2table(F); d = fileparts(mfilename('fullpath')); save(fullfile(d,'comparacion.mat'),'T','A'); writetable(T,fullfile(d,'comparacion.csv'));
end
