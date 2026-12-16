function e = energia_e14(d, P)
% Balance de energia de una corrida en recta, en J. Cada termino se mide por separado (nada sale por diferencia),
% asi la suma de lo gastado contra lo que entrego el pack prueba que no falta ni sobra energia.
C = d.Chassis; W = d.Power; D = d.Driveline; t = d.t; I = @(x) trapz(t,x); wm = W.MotorL2_w; dif = @(x) x(end)^2-x(1)^2;
e.pack = I(W.Battery_v.*W.Battery_i);
g.auxiliares = P.elec.P_aux*(t(end)-t(1)); g.calor_motor_inversor = I(W.E14_calor); g.condensador = 0.5*320e-6*dif(W.Battery_v);
g.giro_rotor = 0.5*P.motor.inercia*dif(wm); eje = I(W.MotorL2_trq.*wm); semi = I(D.MDriveshaftL2.*C.WhlL2_n+D.MDriveshaftR2.*C.WhlR2_n);
g.cadena = eje-g.giro_rotor-semi-I(D.Drexler_calor); g.drexler = I(D.Drexler_calor);
g.giro_ruedas = 0; g.deslizamiento = 0; g.rodadura = 0;
for q = {'L1','R1','L2','R2'}
    s = @(n) C.(['Whl' q{1} '_' n]); g.giro_ruedas = g.giro_ruedas+0.5*P.rueda.inercia*dif(s('n'));
    g.deslizamiento = g.deslizamiento+I(s('Fx').*s('rSlip').*d.vx); g.rodadura = g.rodadura-I(s('My').*s('n'));
end
g.aire = -I(C.Aero_Fx.*d.vx); g.traslacion = 0.5*P.auto.masa*dif(d.vx);
e.gastos = g; e.suma = sum(struct2array(g)); e.error_pct = 100*(e.suma/e.pack-1); e.cadena_pct = 100*g.cadena/(eje-g.giro_rotor);
end
