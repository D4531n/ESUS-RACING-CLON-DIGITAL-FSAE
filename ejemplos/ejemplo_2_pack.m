%% Que pack termina el endurance de 22 km
% Cambia la celda, las celdas en serie (S) y en paralelo (P) y vuelve a correr.
iniciar; celda = 'P50B'; S = 100; Pn = 4;                             % celdas disponibles: MELASTA, P45B, P50B, EVE50PL, RS50 (pack/celdas.json)
A = endurance_e14(celda,S,Pn); R = ajusta_tope(celda,S,Pn);           % A: a fondo.  R: con el limite de potencia que deja 10 % de carga
fprintf('\n%s\nPack: %.1f kWh, %.1f kg de celdas, %.0f V lleno\n',[celda ' ' num2str(S) 'S' num2str(Pn) 'P'],A.kWh_pack,A.kg_celdas,A.Vmax);
fprintf('A fondo: recorre %.1f de 22 km, %.2f kWh por vuelta\n',A.km,A.tabla.kWh(1));
fprintf('Para terminar: limite de %.1f kW, %.1f min, %.2f kWh en total, celdas %.0f °C mas calientes si no se enfrian\n',R.tope_kW,R.t_min,R.kWh,R.dT);
figure('Name','Endurance','Theme','light'); tiledlayout(2,1,'TileSpacing','compact');
nexttile; plot(A.tabla.vuelta,100*A.tabla.carga,'o-',R.tabla.vuelta,100*R.tabla.carga,'o-'); ylabel('Carga [%]'); legend('A fondo','Con limite'); title('Carga al terminar cada vuelta'); grid on
nexttile; plot(A.tabla.vuelta,A.tabla.t_s,'o-',R.tabla.vuelta,R.tabla.t_s,'o-'); ylabel('Tiempo de vuelta [s]'); xlabel('Vuelta'); grid on
