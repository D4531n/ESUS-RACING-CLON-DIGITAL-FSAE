%% Una vuelta de endurance del E14, calculada en milisegundos
iniciar; P = esus_params('rueda.mu_y',1.25);                          % 1,25 g de agarre en curva, igual que en el endurance
 M = esus_motor(P); pista = esus_pista('endurance_michigan_2019');
tic; R = esus_vuelta(P,M,pista,'cerrada',true); fprintf('\nVuelta: %.1f s, %.0f km/h maximo, %.2f kWh (calculada en %.0f ms)\n',R.t,3.6*max(R.v),R.E_kWh,1e3*toc);
figure('Name','Una vuelta','Theme','light'); tiledlayout(3,1,'TileSpacing','compact'); s = cumsum(R.v(1:numel(R.dt)).*R.dt); k = 1:numel(R.dt);
nexttile; plot(s,3.6*R.v(k)); ylabel('km/h'); title('E14 en Michigan 2019, a fondo'); grid on
nexttile; plot(s,R.T(k)); ylabel('Torque [N·m]'); grid on
nexttile; plot(s,R.Pdc(k)/1e3); ylabel('Potencia del pack [kW]'); xlabel('Distancia [m]'); grid on
