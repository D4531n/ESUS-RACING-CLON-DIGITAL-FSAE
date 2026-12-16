function r = correr_e14(nombre, tfin)
% Corre sm_car con el Vehicle y el Maneuver que haya en el espacio base, sin abrir la animacion.
m = 'sm_car';
set_param(m,'SimMechanicsOpenEditorOnUpdate','off','SimscapeLogType','none','StopTime',num2str(tfin));
t0 = tic; evalin('base','clear logsout_sm_car; sim(''sm_car'');'); s = toc(t0);
r = leer_e14(nombre); r.reloj_s = s;
end
