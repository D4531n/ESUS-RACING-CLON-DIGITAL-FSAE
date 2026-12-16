function T = sensibilidad_consumo()
% Cuanto cambia el consumo por vuelta de 100S4P P50B (con el tope que termina) si los datos supuestos estan malos.
R = ajusta_tope('P50B',100,4); op = struct('tope',R.tope_kW*1e3,'km',R.largo/1e3);
b = endurance_e14('P50B',100,4,op); F = {'Base',NaN,NaN,b.kWh,b.kWh,b.tabla.t_s(1),b.tabla.t_s(1)};
L = {'rueda.Crr',0.012,0.025;'aero.Cd',0.80,1.10;'trans.eficiencia',0.95,0.88;'motor.kT_nominal',0.64,0.53;'rueda.radio',0.262,0.275;'elec.P_aux',100,350;'auto.masa',308,330;'rueda.mu_x',1.2,1.7};
for k = 1:size(L,1), x = cell(1,2); for j = 1:2, o = op; o.P = esus_params(L{k,1},L{k,j+1}); x{j} = endurance_e14('P50B',100,4,o); end, F(end+1,:) = {L{k,1},L{k,2},L{k,3},x{1}.kWh,x{2}.kWh,x{1}.tabla.t_s(1),x{2}.tabla.t_s(1)}; end %#ok
o = op; o.mu_y = 1.10; a = endurance_e14('P50B',100,4,o); o.mu_y = 1.50; c = endurance_e14('P50B',100,4,o); F(end+1,:) = {'agarre lateral',1.10,1.50,a.kWh,c.kWh,a.tabla.t_s(1),c.tabla.t_s(1)};
o = op; o.pista = 'autocross_brasil_2019'; o.km = 0.8; a = endurance_e14('P50B',100,4,o); F(end+1,:) = {'pista Brasil 2019 (por 2,168 km)',NaN,NaN,a.kWh_km*R.largo/1e3,a.kWh_km*R.largo/1e3,a.tabla.t_s(1),a.tabla.t_s(1)};
T = cell2table(F,'VariableNames',{'dato','bajo','alto','kWh_bajo','kWh_alto','s_bajo','s_alto'}); writetable(T,fullfile(fileparts(mfilename('fullpath')),'sensibilidad.csv'));
end
