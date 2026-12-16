function T = probar_todo(hasta)
%PROBAR_TODO  Comprueba el clon completo y muestra cada resultado al lado de lo que deberia dar.
%   probar_todo             calculos: motor, vuelta y pack, mas la comparacion con autos reales (menos de 1 minuto, solo MATLAB)
%   probar_todo electrico   ademas pasa una vuelta por el motor, inversor y pack de Simulink
%   probar_todo auto        ademas el auto completo: peso, rodada libre, 75 m, balance de energia y skidpad con piloto
%   T queda con una fila por prueba y se guarda en resultados/probar_todo.csv
if nargin < 1, hasta = 'rapido'; end
n = find(strcmp(hasta,{'rapido','electrico','auto'})); if isempty(n), error('clon:opcion','Opciones: rapido, electrico o auto'); end
if n == 1, evalc('iniciar'); else, iniciar auto; end
T = cell(0,6); r = fileparts(mfilename('fullpath')); g = 9.80665; P = esus_params; t0 = tic;
fprintf('\n1. CALCULOS\n'); x = tic; ok = probar_esus; T(end+1,:) = {'Nivel 1: datos, OptimumLap, formulas a mano y ode45',double(ok),1,0,ok,toc(x)};
M = esus_motor(P); x = tic; B = motor_fuerza_bruta(P); rev('Motor rapido contra el metodo lento: torque maximo [N·m]',max(M.Tmax),max(B.Tmax),1,x);
x = tic; [R,a0] = ajusta_tope('P50B',100,4); L = R.traza; rev('Pack P50B 100S4P: distancia a fondo [km]',a0.km,19.51,0.1,x); rev('Pack P50B 100S4P: limite de potencia para terminar [kW]',R.tope_kW,26.2,0.3,x);
x = tic; c = celdas_e14; c = c.P50B; I = L.Pbat/(100*c.ocv(end)); Rp = 100/4*c.R(end)+0.04; a = sum((L.Pbat-I.^2*Rp).*L.dt)/3.6e6; b = sum(L.Pdc.*L.dt)/3.6e6; rev('Vuelta: lo que sale del pack menos lo que pierde = lo que llega a la barra [kWh]',a,b,0.005,x);
F = readtable(fullfile(r,'datos_fsae','consumo_oficial_endurance.csv')); F = F(F.vueltas == 22,:); C = consumo_ritmo('P50B',100,4,[10 26 80]);   % no es prueba de pasa o falla: muestra cuanto nos alejamos de autos reales
for j = 1:3, k = abs(F.vuelta_s-C.s_km(j)) < 5; fprintf('DATO   Con limite de %2.0f kW calculamos %.1f kWh en 22 km; %2d autos reales de ese ritmo gastaron %.1f (mediana)\n',C.limite_kW(j),C.kWh_22km(j),sum(k),median(F.kWh(k))); end
if n >= 2
    fprintf('\n2. MOTOR, INVERSOR Y PACK EN SIMULINK\n');
    for c = {'P50B',100,4;'MELASTA',100,1}'
        if ~strcmp(c{1},'P50B'), R = ajusta_tope(c{:}); end, x = tic; s = banco_vuelta(R); q = sprintf('%s %dS%dP, una vuelta: ',c{:});
        rev([q 'energia [kWh]'],s.kWh_barra,s.papel.kWh_barra,0.005*s.papel.kWh_barra,x); rev([q 'carga gastada [Ah]'],s.Ah,s.papel.Ah,0.005*s.papel.Ah,x); rev([q 'corriente maxima [A]'],s.Amax,s.papel.Amax,0.03*s.papel.Amax,x);
    end
end
if n >= 3
    fprintf('\n3. AUTO COMPLETO EN SIMULINK\n');
    x = tic; w = pesar_e14; rev('Peso en las cuatro ruedas [kg]',w.total_kg,P.auto.masa,0.5,x); rev('Peso atras [%]',100*w.atras,100*P.auto.frac_trasera,0.2,x);
    x = tic; poner_e14(struct('v0',80/3.6,'t_pedal',100)); q = correr_e14('rodada',3); d = q.datos; v = interp1(d.t,d.vx,1.5); rr = P.rueda.radio; G = P.trans.relacion; A = 0.5*P.aero.rho*P.aero.area*v^2;
    me = P.auto.masa + (4*P.rueda.inercia+P.motor.inercia*G^2)/rr^2; fr = (A*P.aero.Cd + P.rueda.Crr*(P.auto.masa*g+A*P.aero.Cl_abajo))/me;   % aire y rodadura: el roce interno del motor lo paga el pack, aqui y en nivel1
    rev('Rodada libre a 75 km/h: frenado [m/s2]',(interp1(d.t,d.vx,0.5)-interp1(d.t,d.vx,2.5))/2,fr,0.02,x);
    x = tic; poner_e14(struct('v0',0.1,'t_pedal',1)); q = correr_e14('recta',7.5); N = esus_vuelta(P,M,esus_pista('aceleracion_75m')); rev('75 m: auto completo contra calculo simple [s]',q.t75-1,N.t,0.15,x);
    e = energia_e14(q.datos,P); rev('Balance de energia en los 75 m: lo que falta o sobra [%]',e.error_pct,0,1,x);
    x = tic; i = ocho_e14(10.2); q = correr_e14('ocho',(i.largo-12)/10); o = medir_ocho(q.datos,i); rev('Skidpad con piloto: cuanto se sale de la linea [m]',o.desvio_max,0,0.25,x); rev('Skidpad: tiempo de vuelta [s]',o.vuelta,2*pi*i.R/o.v_media,0.1,x);
end
T = cell2table(T,'VariableNames',{'prueba','resultado','deberia','tolerancia','pasa','segundos'}); if ~isfolder(fullfile(r,'resultados')), mkdir(fullfile(r,'resultados')); end
writetable(T,fullfile(r,'resultados','probar_todo.csv')); fprintf('\n%d de %d pruebas pasan (%.0f s)\n',sum(T.pasa),height(T),toc(t0));
if ~all(T.pasa), fprintf('HAY FALLAS: revisa las filas marcadas antes de usar los resultados\n'); end
    function rev(nombre,v1,v2,tol,reloj), T(end+1,:) = {nombre,v1,v2,tol,abs(v1-v2) <= tol,toc(reloj)}; ver_fila(T(end,:)); end
end
function ver_fila(f), s = 'FALLA'; if f{5}, s = 'PASA '; end, fprintf('%s  %-82s %8.3f   deberia %8.3f  (+-%.3f)\n',s,f{1:4}); end
