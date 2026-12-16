function S = esus_sensibilidad()
%ESUS_SENSIBILIDAD  Mueve cada dato incierto a su valor bajo y alto, de a uno, y mide cuanto cambian las pruebas.
[P,T] = esus_params; b = esus_pruebas(P);
q = T(ismember(T.estado,{'supuesto','declarado','cad'}) & T.bajo < T.alto & ~startsWith(T.nombre,'ctrl.'),:);
q = [q; T(ismember(T.nombre,{'motor.kT_nominal','bat.capacidad','ctrl.debilita'}),:)];
c = {'t75','t_auto','kWh_22km'}; D = zeros(height(q),6);
for i = 1:height(q)
    for j = 1:2
        x = q.bajo(i); if j == 2, x = q.alto(i); end
        if strcmp(q.nombre{i},'motor.kT_nominal') && x < 0.611, a = {'motor.T_pico',x*P.motor.I_pico}; else, a = {}; end
        r = esus_pruebas(esus_params(q.nombre{i},x,a{:}));
        for k = 1:3, D(i,2*k-2+j) = r.(c{k}) - b.(c{k}); end
    end
end
S = [q(:,{'nombre','valor','bajo','alto','unidad','estado'}) array2table(round(D,3),'VariableNames', ...
    {'t75_bajo','t75_alto','auto_bajo','auto_alto','kWh_bajo','kWh_alto'})];
S.rango_auto = max(abs(D(:,3:4)),[],2); S = sortrows(S,'rango_auto','descend');
end
