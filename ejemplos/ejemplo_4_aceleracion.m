%% El auto completo en Simulink: 75 m a fondo
iniciar auto; P = esus_params; poner_e14(struct('v0',0.1,'t_pedal',0.5)); r = correr_e14('aceleracion_75m',6.5);              % el pedal baja a los 0,5 s d = r.datos;
fprintf('\n75 m en %.2f s, sale a %.0f km/h (%.0f s de calculo)\n',r.t75-0.5,r.v75_kmh,r.reloj_s);
figure('Name','75 m','Theme','light'); tiledlayout(3,1,'TileSpacing','compact'); nexttile; plot(d.t,3.6*d.vx); ylabel('km/h'); title('E14 completo, 75 m'); grid on
nexttile; plot(d.t,d.Power.MotorL2_trq); ylabel('Torque [N·m]'); grid on
nexttile; plot(d.t,d.Power.Battery_v); ylabel('Voltaje del pack [V]'); xlabel('Tiempo [s]'); grid on
