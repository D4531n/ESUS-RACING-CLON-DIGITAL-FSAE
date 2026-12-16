function esus_caracteriza()
%ESUS_CARACTERIZA  Fase 1 completa: pruebas, barridos, sensibilidad, figuras y FICHA.md. Todo sale de esus_params.
aqui = fileparts(mfilename('fullpath')); addpath(aqui, fullfile(aqui,'nivel1')); res = fullfile(aqui,'resultados');
[P,T] = esus_params; M = esus_motor(P); P0 = P.trans.relacion; Gg = 4.4;         % Gg = relacion que se propone revisar
b = esus_pruebas(P,'esus',M); c = esus_pruebas(esus_params('trans.relacion',Gg),'esus',M); ol = esus_pruebas(P,'optimumlap',M);

% Barrido de relacion en tres condiciones
G = [2.8 P0 3.6 4 4.4 4.8 5.2]; cond = {'Caso base','Batería baja (340 V)','Constante de torque 0,53'};
arg = {{},{},{'motor.T_pico',0.53*P.motor.I_pico,'motor.kT_nominal',0.53}}; V = [370 340 370]; t75 = zeros(numel(G),3); tau = t75;
for k = 1:3
    Mk = esus_motor(esus_params(arg{k}{:}),V(k));
    for j = 1:numel(G), r = esus_pruebas(esus_params(arg{k}{:},'trans.relacion',G(j)),'esus',Mk); t75(j,k) = r.t75; tau(j,k) = r.t_auto; end
end
writetable(array2table([G' t75 tau],'VariableNames',{'relacion','t75_base','t75_bat_baja','t75_kT053','auto_base','auto_bat_baja','auto_kT053'}),fullfile(res,'barrido_relacion.csv'));

% Tiempo contra energia en 22 km, moviendo el tope de potencia
cap = [12 15 18 20 25 30 40 80]*1e3; E = zeros(numel(cap),2); te = E; Ir = E; gg = [P0 Gg];
for k = 1:2, for j = 1:numel(cap)
    r = esus_pruebas(esus_params('ctrl.P_tope',cap(j),'trans.relacion',gg(k))); E(j,k) = r.kWh_22km; te(j,k) = r.t_endu; Ir(j,k) = r.Irms_endu;
end, end
writetable(array2table([cap'/1e3 E te Ir],'VariableNames',{'tope_kW','kWh_base','kWh_prop','t_base','t_prop','Irms_base','Irms_prop'}),fullfile(res,'barrido_energia.csv'));
Epack = P.bat.serie*P.bat.V_nominal*P.bat.capacidad/1e3; Eutil = 0.9*Epack;      % 10 % de reserva
Pc = interp1(E(:,1),cap/1e3,Eutil); tc = interp1(E(:,1),te(:,1),Eutil); tcg = interp1(E(:,2),te(:,2),Eutil); Ic = interp1(E(:,1),Ir(:,1),Eutil); Icg = interp1(E(:,2),Ir(:,2),Eutil);
S = esus_sensibilidad; writetable(S,fullfile(res,'sensibilidad.csv'));
V2 = [420 370 350 340]; Pm = arrayfun(@(v) esus_motor(P,v).Pmec/1e3,V2);

%% Figuras
col = [42 120 214; 27 175 122; 237 161 0]/255; ti = [0.2 0.2 0.2];
f = nueva([1250 470]); tl = tiledlayout(f,1,2,'TileSpacing','compact','Padding','compact');
tit = {'75 m desde detenido','Vuelta autocross Brasil 2019'}; dat = {t75,tau};
for a = 1:2
    x = nexttile(tl); hold(x,'on');
    for k = 1:3, h(k) = plot(x,G,dat{a}(:,k),'-o','Color',col(k,:),'MarkerFaceColor',col(k,:),'MarkerEdgeColor','w','LineWidth',2,'MarkerSize',8); end %#ok<AGROW>
    estilo(x,tit{a},'relación final (corona / piñón)','segundos'); xline(x,P0,':','planilla 3,2','Color',ti,'LabelVerticalAlignment','bottom','LabelOrientation','horizontal');
    if a == 2, legend(x,h,cond,'Location','northeast','Box','off','TextColor',ti); end
end
guardar(f,fullfile(res,'relacion.png'));

f = nueva([900 480]); x = axes(f); hold(x,'on'); n = 8; Z = flipud(S(1:n,:));
for i = 1:n
    barh(x,i,Z.auto_bajo(i),0.55,'FaceColor',col(1,:),'EdgeColor','none'); barh(x,i,Z.auto_alto(i),0.55,'FaceColor',[227 73 72]/255,'EdgeColor','none');
end
xline(x,0,'Color',ti); nom = {'rueda.mu_y','Agarre lateral';'trans.relacion','Relación final';'motor.kT_nominal','Constante de torque';'aero.Cl_abajo','Carga aerodinámica'; ...
    'rueda.mu_x','Agarre longitudinal';'trans.eficiencia','Eficiencia de transmisión';'auto.masa','Masa con piloto';'aero.area','Área frontal';'rueda.inercia','Inercia de rueda'};
lab = cell(n,1); for i = 1:n, q = strcmp(nom(:,1),Z.nombre{i}); if any(q), q = nom{q,2}; else, q = Z.nombre{i}; end, lab{i} = sprintf('%s (%s a %s)',q,coma(Z.bajo(i)),coma(Z.alto(i))); end
set(x,'YTick',1:n,'YTickLabel',lab); estilo(x,'Cuánto mueve la vuelta cada dato que no está medido','cambio en la vuelta autocross, segundos (negativo = más rápido)',''); x.XGrid = 'on'; x.YGrid = 'off'; ylim(x,[0.4 n+0.6]);
legend(x,flipud(x.Children(end-1:end)),{'con el valor bajo','con el valor alto'},'Location','southeast','Box','off','TextColor',ti);
guardar(f,fullfile(res,'sensibilidad.png'));

f = nueva([900 480]); x = axes(f); hold(x,'on');
for k = 1:2, hh(k) = plot(x,E(:,k),te(:,k),'-o','Color',col(k,:),'MarkerFaceColor',col(k,:),'MarkerEdgeColor','w','LineWidth',2,'MarkerSize',8); end %#ok<AGROW>
estilo(x,'Endurance: tiempo por vuelta contra energía en 22 km','energía sacada del pack, kWh','segundos por vuelta (Michigan 2019)');
xline(x,Eutil,'-',sprintf('pack con 10 %% de reserva: %s kWh',coma(Eutil,1)),'Color',ti,'LabelOrientation','horizontal','LabelHorizontalAlignment','right');
for j = [2 4 6 8], text(x,E(j,1),te(j,1)+1.1,sprintf('%d kW',cap(j)/1e3),'Color',ti,'FontSize',10); end
legend(x,hh,{['relación ' coma(P0,1)],['relación ' coma(Gg,1)]},'Location','northeast','Box','off','TextColor',ti);
guardar(f,fullfile(res,'energia_endurance.png'));

%% Ficha
w = fopen(fullfile(aqui,'FICHA.md'),'w','n','UTF-8'); p = @(varargin) fprintf(w,varargin{:});
p('# Ficha del E14 para simulación\n\nLa genera `esus_caracteriza.m` desde `esus_params.m`. No editar a mano.\n\n');
p('## Resultados con los datos de hoy\n\n| Prueba | Relación %s | Relación %s |\n|---|---|---|\n',coma(P0,1),coma(Gg,1));
fila = @(n,k,d,u) p('| %s | %s %s | %s %s |\n',n,coma(b.(k),d),u,coma(c.(k),d),u);
fila('75 m desde detenido','t75',2,'s'); fila('Skidpad, una vuelta','t_skid',2,'s'); fila('Autocross Brasil 2019','t_auto',2,'s'); fila('Vuelta de endurance Michigan 2019, a fondo','t_endu',1,'s');
fila('Energía en 22 km a fondo','kWh_22km',1,'kWh'); fila('Corriente eficaz del motor a fondo','Irms_endu',0,'Arms');
p('| Vuelta gastando solo %s kWh en 22 km | %s s | %s s |\n| Corriente eficaz en ese caso | %s Arms | %s Arms |\n\n',coma(Eutil,1),coma(tc,1),coma(tcg,1),coma(Ic,0),coma(Icg,0));
p('El tope de potencia que deja terminar con 10 %% de reserva es de unos %s kW. La corriente continua de la hoja es %d Arms.\n\n',coma(Pc,0),P.motor.I_continua);
p('Torque máximo: %s N·m. Potencia mecánica máxima según el voltaje del pack en vacío: ',coma(M.Tmax(1),0)); fin = {', ',', ',' y ','.'}; for i = 1:4, p('%s kW a %d V%s',coma(Pm(i),0),V2(i),fin{i}); end
p('\n\n![Relación](resultados/relacion.png)\n\n![Energía](resultados/energia_endurance.png)\n\n![Sensibilidad](resultados/sensibilidad.png)\n\n');
p('## Qué medir primero\n\n| Dato | Rango | Cambio en la vuelta autocross |\n|---|---|---|\n');
for i = 1:6, p('| `%s` | %s a %s %s | %s s a %s s |\n',S.nombre{i},coma(S.bajo(i)),coma(S.alto(i)),S.unidad{i},coma(S.auto_bajo(i),2),coma(S.auto_alto(i),2)); end
p('\n## Para OptimumLap\n\nCon las simplificaciones de OptimumLap, MATLAB da: 75 m %s s, autocross %s s, Michigan %s s. Los pasos están en `optimumlap/CARGAR_E14.md`.\n\n',coma(ol.t75,2),coma(ol.t_auto,2),coma(ol.t_endu,2));
p('## Todos los datos\n\n| Dato | Valor | Unidad | Rango | Estado | Fuente |\n|---|---|---|---|---|---|\n');
for i = 1:height(T), p('| `%s` | %s | %s | %s a %s | %s | %s |\n',T.nombre{i},coma(T.valor(i)),T.unidad{i},coma(T.bajo(i)),coma(T.alto(i)),T.estado{i},T.fuente{i}); end
fclose(w);
fprintf('Base: 75 m %.2f | autocross %.2f | Michigan %.2f | %.2f kWh. Tope para terminar %.1f kW: %.1f s (G %.1f) y %.1f s (G %.1f), %.0f y %.0f Arms\n',b.t75,b.t_auto,b.t_endu,b.kWh_22km,Pc,tc,P0,tcg,Gg,Ic,Icg);
    function estilo(x,t,xl,yl), title(x,t,'Color',ti); xlabel(x,xl); ylabel(x,yl); set(x,'Color','w','Box','off','YGrid','on','GridAlpha',0.12,'FontSize',11,'XColor',ti,'YColor',ti); end
end
function f = nueva(t), f = figure('Visible','off','Color','w','Position',[50 50 t]); try, theme(f,'light'); catch, end, end
function guardar(f,n), exportgraphics(f,n,'Resolution',140); close(f); end
function s = coma(x,d), if nargin < 2, s = sprintf('%.5g',x); else, s = sprintf('%.*f',d,x); end, s = strrep(s,'.',','); end
