%% Nuestro consumo calculado contra lo que midio la FSAE en autos reales
% Datos: tablas oficiales "Energy Meter" de Formula SAE Electric Michigan 2022, 2025 y 2026 (datos_fsae/). Solo autos que terminaron las 22 vueltas.
iniciar; r = fileparts(which('iniciar')); F = readtable(fullfile(r,'datos_fsae','consumo_oficial_endurance.csv')); F = F(F.vueltas == 22,:); R = ajusta_tope('P50B',100,4);
x = R.t_min*60/22; k = abs(F.vuelta_s-x) < 5; fprintf('\nNuestro calculo: %.2f kWh a %.1f s por km. %d autos reales de ese ritmo (+-5 s) gastaron entre %.2f y %.2f kWh, mediana %.2f\n',R.kWh,x,sum(k),min(F.kWh(k)),max(F.kWh(k)),median(F.kWh(k)));
figure('Name','Contra autos reales','Theme','light'); hold on; a = unique(F.anio); c = [0.60 0.64 0.70; 0.30 0.42 0.62; 0.10 0.16 0.30];
for j = 1:numel(a), q = F.anio == a(j); scatter(F.vuelta_s(q),F.kWh(q),42,c(j,:),'filled'); end
plot(x,R.kWh,'p','MarkerSize',17,'MarkerFaceColor',[0.93 0.40 0.08],'MarkerEdgeColor','w'); text(x+1.2,R.kWh+0.15,'E14 calculado, P50B 100S4P'); grid on; xlabel('Tiempo medio por vuelta de 1 km [s]'); ylabel('Energia en 22 km [kWh]');
title('Energia en endurance: E14 calculado y autos reales de Michigan'); legend([compose('Michigan %d',a); {'E14 calculado'}],'Location','northeast'); hold off
