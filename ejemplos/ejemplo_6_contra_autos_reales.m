%% Nuestro consumo calculado contra lo que midio la FSAE en autos reales
% Datos: tablas oficiales "Energy Meter" de Formula SAE Electric Michigan 2022, 2025 y 2026 (datos_fsae/). Solo autos que terminaron las 22 vueltas.
iniciar; r = fileparts(which('iniciar')); F = readtable(fullfile(r,'datos_fsae','consumo_oficial_endurance.csv')); F = F(F.vueltas == 22,:); T = consumo_ritmo('P50B',100,4); disp(T);
x = T.s_km(end); k = abs(F.vuelta_s-x) < 5; fprintf('A fondo: %.1f s por km y %.2f kWh en 22 km. %d autos reales de ese ritmo (+-5 s): entre %.2f y %.2f kWh, mediana %.2f\n',x,T.kWh_22km(end),sum(k),min(F.kWh(k)),max(F.kWh(k)),median(F.kWh(k)));
figure('Name','Contra autos reales','Theme','light'); hold on; a = unique(F.anio); c = [0.60 0.64 0.70; 0.30 0.42 0.62; 0.10 0.16 0.30];
for j = 1:numel(a), q = F.anio == a(j); scatter(F.vuelta_s(q),F.kWh(q),42,c(j,:),'filled'); end
plot(T.s_km,T.kWh_22km,'-o','LineWidth',2,'Color',[0.93 0.40 0.08],'MarkerFaceColor',[0.93 0.40 0.08]);
for j = [4 6 9], text(T.s_km(j)+1.5,T.kWh_22km(j)+0.1,sprintf('%g kW',T.limite_kW(j)),'Color',[0.75 0.28 0.02]); end
grid on; xlabel('Segundos por km'); ylabel('Energia en 22 km [kWh]'); title('Energia en endurance: E14 calculado y autos reales de Michigan'); legend([compose('Michigan %d',a); {'E14 calculado, segun limite de potencia'}],'Location','northeast'); hold off
