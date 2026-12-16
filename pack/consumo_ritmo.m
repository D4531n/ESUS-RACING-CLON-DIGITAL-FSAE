function T = consumo_ritmo(celda, S, Pn, kW)
%CONSUMO_RITMO  Cuanta energia pide el auto segun el ritmo. Corre la primera vuelta con distintos limites de potencia y la lleva a 22 km.
%   T = consumo_ritmo('P50B',100,4)    columnas: limite_kW, s_km (segundos por km), kWh_22km
if nargin < 4, kW = [8 10 12 16 20 26 35 50 80]; end
F = zeros(numel(kW),3); op = struct('mapas',[]); op.km = 2; op.mapas = [];
for k = 1:numel(kW), op.tope = kW(k)*1e3; R = endurance_e14(celda,S,Pn,op); op.mapas = R.mapas; F(k,:) = [kW(k) R.traza.t/R.largo*1e3 R.traza.E_kWh/R.largo*22e3]; end
T = array2table(F,'VariableNames',{'limite_kW','s_km','kWh_22km'});
end
