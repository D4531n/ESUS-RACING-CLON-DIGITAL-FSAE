function [T, r] = incertidumbre(celda, S, Pn, N)
%INCERTIDUMBRE  Repite el endurance N veces moviendo a la vez todos los datos que todavia no se han medido, cada uno dentro de su rango.
%   [T,r] = incertidumbre('P50B',100,4,100)   T = una fila por caso; r = valores que dejan fuera el 5 % mas bajo y el 5 % mas alto
if nargin < 4, N = 100; end
L = {'rueda.Crr',0.012,0.025;'aero.Cd',0.80,1.10;'trans.eficiencia',0.88,0.95;'motor.kT_nominal',0.53,0.64;'rueda.radio',0.262,0.275;'elec.P_aux',100,350;'auto.masa',308,330;'rueda.mu_x',1.2,1.7};
n = size(L,1); g = RandStream('mt19937ar','Seed',14); u = rand(g,N,n+2); F = zeros(N,5);     % semilla fija: a todos les da lo mismo
for k = 1:N
    v = cell(1,2*n); for j = 1:n, v{2*j-1} = L{j,1}; v{2*j} = L{j,2}+u(k,j)*(L{j,3}-L{j,2}); end
    [R,a] = ajusta_tope(celda,S,Pn,struct('P',esus_params(v{:}),'mu_y',1.1+0.4*u(k,n+1),'Rc',0.02+0.04*u(k,n+2)));
    F(k,:) = [a.km a.tabla.kWh(1) R.tope_kW R.kWh R.dT];
end
T = array2table(F,'VariableNames',{'km_a_fondo','kWh_vuelta_a_fondo','limite_kW','kWh_22km','dT'}); q = sort(F); i = max(1,round(N*[0.05 0.5 0.95]));
r = array2table(q(i,:),'VariableNames',T.Properties.VariableNames,'RowNames',{'bajo (5 %)','centro','alto (95 %)'});
end
