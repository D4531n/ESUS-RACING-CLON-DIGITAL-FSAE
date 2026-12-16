%% Que pasa si cambio un dato del auto
% Todos los datos estan en esus_params.m, con unidad, rango y fuente. Para probar un valor no hace falta editar nada:
iniciar; [~,T] = esus_params; disp(T(1:8,:)); pista = esus_pista('autocross_brasil_2019'); dato = 'trans.relacion'; valores = 2.8:0.2:5;
t = zeros(size(valores)); for k = 1:numel(valores), P = esus_params(dato,valores(k)); R = esus_vuelta(P,esus_motor(P),pista); t(k) = R.t; end
figure('Name','Cambiar un dato','Theme','light'); plot(valores,t,'o-'); xlabel(dato); ylabel('Vuelta de autocross [s]'); title('Tiempo segun la relacion de la cadena'); grid on
