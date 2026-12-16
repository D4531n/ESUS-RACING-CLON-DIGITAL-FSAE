function ok = probar_esus()
%PROBAR_ESUS  Pruebas automaticas del nivel 1. Correr despues de cualquier cambio: todo debe decir PASA.
addpath(fileparts(mfilename('fullpath')), fullfile(fileparts(mfilename('fullpath')),'nivel1'));
ok = true; [P,T] = esus_params; M = esus_motor(P); g = 9.81;
rev('Cada dato dentro de su rango, con fuente', all(T.bajo<=T.valor & T.valor<=T.alto) && all(strlength(T.fuente)>0), sprintf('%d datos',height(T)));

% Auto antiguo de OptimumLap: misma entrada, mismo resultado en tres pistas
Q = esus_params('auto.masa',330,'aero.Cd',0.8,'aero.Cl_abajo',1.0,'aero.area',1.026,'aero.rho',1.226,'trans.relacion',3.5);
I = esus_motor(Q); I.Tmax = min(220, 80e3./I.w); v0 = 500*pi/30/3.5*0.27;
ref = {'autocross_brasil_2019',63.38,false; 'aceleracion_75m',4.07,false; 'endurance_michigan_2019',146.45,true};
for k = 1:3
    R = esus_vuelta(Q,I,esus_pista(ref{k,1}),'modo','optimumlap','v0',v0,'cerrada',ref{k,3}); e = 100*(R.t/ref{k,2}-1);
    rev(['Igual a OptimumLap (auto antiguo): ' ref{k,1}], abs(e)<1, sprintf('%.2f s contra %.2f s, %+.2f %%',R.t,ref{k,2},e));
end
e = 100*(M.chequeo.V_potencia_pico/630-1); rev('Voltaje para potencia pico segun la hoja EMRAX', abs(e)<5, sprintf('%.0f V contra 630 V, %+.1f %%',M.chequeo.V_potencia_pico,e));
rev('Nunca pasa 80 kW, 400 A pico ni 420 A de bateria', max(M.Pdc(:))<=80e3 && max(M.I)*sqrt(2)<=400.01, sprintf('%.1f kW, %.0f Arms',max(M.Pdc(:))/1e3,max(M.I)));

R = esus_vuelta(P,M,esus_pista('skidpad_una_vuelta'),'cerrada',true); q = 0.5*P.aero.rho*P.aero.area*P.aero.Cl_abajo;
v = sqrt(P.rueda.mu_y*P.auto.masa*g/(P.auto.masa/9.125 - P.rueda.mu_y*q)); t = 2*pi*9.125/v;
rev('Skidpad igual a la formula a mano', abs(R.t/t-1)<0.005, sprintf('%.3f s contra %.3f s',R.t,t));

R = esus_vuelta(P,M,esus_pista('aceleracion_75m'));              % contraste: misma fisica, otro metodo (ode45 en el tiempo)
[to,xo] = ode45(@(t,x) [x(2); acel(x(2))],[0 10],[0;0.01],odeset('RelTol',1e-8,'MaxStep',0.01)); te = interp1(xo(:,1),to,75);
rev('75 m igual a integracion en el tiempo con ode45', abs(R.t/te-1)<0.005, sprintf('%.3f s contra %.3f s',R.t,te));

a = esus_vuelta(P,M,esus_pista('autocross_brasil_2019',0.1)); b = esus_vuelta(P,M,esus_pista('autocross_brasil_2019',0.05));
rev('El paso de calculo no cambia el resultado', abs(a.t/b.t-1)<0.001, sprintf('%.3f s con 10 cm, %.3f s con 5 cm',a.t,b.t));
if ok, disp('TODO PASA'), else, disp('HAY FALLAS'), end
    function ax = acel(V)
        r = P.rueda; G = P.trans.relacion; q2 = 0.5*P.aero.rho*P.aero.area*V^2; N = P.auto.masa*g + q2*P.aero.Cl_abajo;
        Re = q2*P.aero.Cd + r.Crr*N; Fm = M.T(V/r.radio*G)*G*P.trans.eficiencia/r.radio;
        me = P.auto.masa + (4*r.inercia + P.motor.inercia*G^2)/r.radio^2; ax = 0;
        for it = 1:40, ax = (min(Fm, r.mu_x*(N*P.auto.frac_trasera + P.auto.masa*ax*P.auto.h_cg/P.auto.batalla)) - Re)/me; end
    end
    function rev(n,c,d), if c, s='PASA '; else, s='FALLA'; ok=false; end, fprintf('%s  %-58s %s\n',s,n,d); end
end
