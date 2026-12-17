function g = garaje()
%GARAJE  El E14 en una ventana. Escribe:  garaje
%   Garaje    cambias bateria, cadena, peso o agarre y ves cuanto ganas o pierdes contra el auto de hoy. Solo necesita MATLAB.
%   Sistema   los diagramas de Simulink con los valores de tu auto. Pinchas un bloque y se abre. Necesita el auto completo cargado.
% Todos los numeros salen de las funciones del clon: esus_vuelta, endurance_e14 y cambiar_e14.
iniciar; ya = findall(groot,'Type','figure','Tag','garaje_e14'); if ~isempty(ya), figure(ya(1)); if nargout, g = ya(1).UserData; end, return, end
K = struct('fondo',[.043 .051 .071],'panel',[.078 .094 .129],'borde',[.15 .18 .24],'texto',[.91 .93 .95],'suave',[.60 .65 .72],'rojo',[.88 .20 .23],'azul',[.47 .70 .92],'bien',[.33 .78 .52],'mal',[.95 .52 .40]);
P0 = esus_params; hoy = struct('celda','MELASTA','paralelo',1,'relacion',P0.trans.relacion,'tope_kW',80,'masa',P0.auto.masa,'agarre',P0.rueda.mu_y,'Cl',P0.aero.Cl_abajo,'Cd',P0.aero.Cd); c = hoy; H = []; A = []; parte = 3; D = []; ver = 'autocross'; puesto = [];
ss = get(groot,'ScreenSize'); w_ = min(1500,ss(3)-50); h_ = min(880,ss(4)-100); fuente = 'Helvetica'; if ispc, fuente = 'Segoe UI'; end
fig = uifigure('Name','E14, clon digital de ESUS Racing','Tag','garaje_e14','Color',K.fondo,'Position',[(ss(3)-w_)/2 40 w_ h_]); try theme(fig,'dark'); catch, end
raiz = reja(fig,{50,'1x'},{'1x'},[14 14 14 8],10); alto = reja(raiz,{'1x'},{260,110,110,'1x',380},[0 4 0 4],8); letra(alto,'E14  |  ESUS Racing',20,K.texto,true); bG = uibutton(alto,'Text','Garaje','ButtonPushedFcn',@(~,~) pestana('garaje')); bS = uibutton(alto,'Text','Sistema','ButtonPushedFcn',@(~,~) pestana('sistema')); estado = letra(alto,'Abriendo el E14...',13,K.suave,false); estado.Layout.Column = 5; estado.HorizontalAlignment = 'right'; drawnow      % que se vea altiro que esta abriendo
cuerpo = reja(raiz,{'1x'},{'1x',0},[0 0 0 0],0); cuerpo.ColumnSpacing = 0;

% ---------------------------------------------------------------- Garaje
pG = reja(cuerpo,{'1x'},{'1x',330},[0 0 0 0],12); izq = reja(pG,{'1x',106},{'1.2x','1x'},[0 0 0 0],12);
p3 = uipanel(izq,'BackgroundColor',K.panel,'BorderColor',K.borde); ax = axes(p3,'Units','normalized','Position',[0 0 1 1]); escena(ax); auto = dibujar_auto(ax,K.rojo,false);
pc = uipanel(izq,'BackgroundColor',K.panel,'BorderColor',K.borde); rc = reja(pc,{30,'1x',42},{'1x','1x','1x'},[12 10 12 12],8); op = {'autocross','Autocross';'motor','Motor';'bateria','Batería, 22 km'}; bC = gobjects(1,3); for k_ = 1:3, bC(k_) = uibutton(rc,'Text',op{k_,2},'ButtonPushedFcn',@(~,~) grafico(op{k_,1})); end
pa = uipanel(rc,'BackgroundColor',K.panel,'BorderType','none'); pa.Layout.Row = 2; pa.Layout.Column = [1 3]; gx = axes(pa,'Units','normalized','Position',[.115 .15 .845 .75]); frase = letra(rc,'',13,K.texto,false); frase.Layout.Row = 3; frase.Layout.Column = [1 3]; frase.WordWrap = 'on'; frase.VerticalAlignment = 'top';
pf = reja(izq,{'1x'},repmat({'1x'},1,6),[0 0 0 0],10); pf.Layout.Row = 2; pf.Layout.Column = [1 2]; nom = {'75 m','Autocross','Velocidad máxima','Endurance, 22 km','Calor de las celdas','Peso con piloto'}; F = struct('v',{},'d',{});
for k_ = 1:6, p_ = uipanel(pf,'BackgroundColor',K.panel,'BorderColor',K.borde); r_ = reja(p_,{18,'1x',18},{'1x'},[12 8 8 8],2); letra(r_,nom{k_},12,K.suave,false); F(k_).v = letra(r_,'-',22,K.texto,true); F(k_).d = letra(r_,'',12,K.suave,false); end
pd = uipanel(pG,'BackgroundColor',K.panel,'BorderColor',K.borde); q_ = {'paralelo','Celdas en paralelo',[1 6],'%.0f','';'relacion','Relación de cadena',[3 8],'%.1f','trans.relacion';'tope_kW','Límite de potencia, kW',[10 80],'%.0f','';'masa','Peso base, kg',[290 330],'%.0f','auto.masa'; ...
    'agarre','Agarre, g',[1.2 1.7],'%.2f','rueda.mu_y';'Cl','Carga aérea, Cl',[-.2 .6],'%.2f','aero.Cl_abajo';'Cd','Aire en contra, Cd',[.8 1.1],'%.2f','aero.Cd'};
[~,T] = esus_params; n_ = size(q_,1); rd = reja(pd,[{22,30},repmat({20,20},1,n_),{'1x',32,32,32}],{'1x',64},[16 12 16 14],5); t_ = letra(rd,'Batería',13,K.texto,true); t_.Layout.Column = [1 2];
Q_ = celdas_e14; nc = fieldnames(Q_); nc = [nc cellfun(@(a) Q_.(a).nombre,nc,'UniformOutput',false)]; nc = [nc(strcmp(nc(:,1),'MELASTA'),:); nc(~strcmp(nc(:,1),'MELASTA'),:)]; dC = uidropdown(rd,'Items',nc(:,2)','ItemsData',nc(:,1)','Value',c.celda,'ValueChangedFcn',@(s_,~) cambio('celda',s_.Value)); dC.Layout.Column = [1 2]; U = struct;
for k_ = 1:n_
    f_ = q_{k_,1}; x_ = letra(rd,q_{k_,2},13,K.texto,false); x_.Layout.Row = 2*k_+1; x_.Layout.Column = 1; U.(f_).fmt = q_{k_,4}; i_ = strcmp(T.nombre,q_{k_,5}); if any(i_), x_.Text = [q_{k_,2} '  (' strrep(T.estado{i_},'cad','del CAD') ')']; x_.Tooltip = T.fuente{i_}; end
    U.(f_).n = letra(rd,'',13,K.texto,true); U.(f_).n.Layout.Row = 2*k_+1; U.(f_).n.Layout.Column = 2; U.(f_).n.HorizontalAlignment = 'right';
    s_ = uislider(rd,'MajorTicks',[],'MajorTickLabels',{},'MinorTicks',[],'Limits',q_{k_,3},'Value',c.(f_),'ValueChangingFcn',@(~,e) escribe(f_,e.Value),'ValueChangedFcn',@(s_,~) cambio(f_,s_.Value)); s_.Layout.Row = 2*k_+2; s_.Layout.Column = [1 2]; U.(f_).s = s_;
end
b_ = uibutton(rd,'Text','Buscar el límite para terminar 22 km','ButtonPushedFcn',@(~,~) buscar()); fila(b_,2*n_+4); b_ = uibutton(rd,'Text','Volver al E14 de hoy','ButtonPushedFcn',@(~,~) fijar(hoy)); fila(b_,2*n_+5); b_ = uibutton(rd,'Text','Ver este auto en Simulink','BackgroundColor',K.rojo,'FontColor','w','FontWeight','bold','ButtonPushedFcn',@(~,~) pestana('sistema')); fila(b_,2*n_+6);

% ---------------------------------------------------------------- Sistema
pS = reja(cuerpo,{'1x'},{300,'1x'},[0 0 0 0],12); L = partes_e14; rl = reja(pS,[repmat({'1x'},1,numel(L))],{'1x'},[0 0 0 0],8); bP = gobjects(1,numel(L));
for k_ = 1:numel(L), bP(k_) = uibutton(rl,'Text',sprintf('%d. %s\n%s',k_,L(k_).titulo,L(k_).hace),'WordWrap','on','HorizontalAlignment','left','FontSize',12,'ButtonPushedFcn',@(~,~) elegir(k_)); end
rs = reja(pS,{24,'1x',36},{'1x',170,220,170},[0 0 0 0],10); aviso = letra(rs,'',13,K.texto,false); aviso.Layout.Column = [1 4]; pz = uipanel(rs,'BackgroundColor','w','BorderColor',K.borde); pz.Layout.Row = 2; pz.Layout.Column = [1 4]; dx = axes(pz,'Units','normalized','Position',[.01 .01 .98 .98]); axis(dx,'off'); dx.Toolbar = [];
resul = letra(rs,'',13,K.texto,false); resul.WordWrap = 'on'; resul.Layout.Row = 3; resul.Layout.Column = 1; bA = uibutton(rs,'Text','Abrir en Simulink','ButtonPushedFcn',@(~,~) abrir(L(parte).ruta)); bM = uibutton(rs,'Text','Pasar mi auto a Simulink','ButtonPushedFcn',@(~,~) pasar()); bR = uibutton(rs,'Text','Correr 75 m','ButtonPushedFcn',@(~,~) correr());

for x_ = findall(fig,'-property','FontName')', try x_.FontName = fuente; catch, end, end
pestana('garaje'); fijar(hoy); g = struct('fig',fig,'fijar',@fijar,'pestana',@pestana,'grafico',@grafico,'elegir',@elegir,'dibujar',@dibujar,'buscar',@buscar,'pasar',@pasar,'correr',@correr,'leer',@leer); fig.UserData = g; if ~nargout, clear g, end

    % ------------------------------------------------------------ piezas de la ventana
    function r = reja(p, filas, cols, borde, esp), r = uigridlayout(p,'RowHeight',filas,'ColumnWidth',cols,'Padding',borde,'RowSpacing',esp,'ColumnSpacing',esp,'BackgroundColor',K.fondo); if isa(p,'matlab.ui.container.Panel'), r.BackgroundColor = K.panel; end, end
    function x = letra(p, txt, tam, color, fuerte), x = uilabel(p,'Text',txt,'FontSize',tam,'FontColor',color); if fuerte, x.FontWeight = 'bold'; end, end
    function fila(b, r), b.Layout.Row = r; b.Layout.Column = [1 2]; end
    function pestana(cual)
        si = strcmp(cual,'garaje'); v = {0,'1x'}; cuerpo.ColumnWidth = v([si ~si]+1); marca(bG,si); marca(bS,~si); if ~si, elegir(parte); end
    end
    function s = leer, s = struct('A',A,'D',D,'aviso',aviso.Text,'resul',resul.Text,'puesto',puesto); end
    function marca(b, si), if si, b.BackgroundColor = K.rojo; b.FontColor = [1 1 1]; b.FontWeight = 'bold'; else, b.BackgroundColor = K.panel; b.FontColor = K.suave; b.FontWeight = 'normal'; end, end
    function escribe(f, v), if strcmp(f,'paralelo'), v = round(v); end, U.(f).n.Text = es(v,U.(f).fmt); end
    % ------------------------------------------------------------ el auto
    function cambio(f, v)
        if isnumeric(v), v = str2double(sprintf(U.(f).fmt,v)); end, c.(f) = v; if strcmp(f,'celda'), if strcmp(v,'MELASTA'), c.paralelo = 1; elseif c.paralelo == 1, c.paralelo = 4; end, end, fijar(c);
    end
    function fijar(x)
        c = x; dC.Value = c.celda; U.paralelo.s.Enable = ~strcmp(c.celda,'MELASTA'); for f = fieldnames(U)', U.(f{1}).s.Value = c.(f{1}); escribe(f{1},c.(f{1})); end
        estado.Text = 'Calculando...'; drawnow; if isempty(H), H = auto_juego(hoy,true); end, A = auto_juego(c,true); ficha; grafico(ver); m = 'el E14 de hoy'; if ~isequal(c,hoy), m = sprintf('%s 100S%dP, cadena %s, %s kW',strtok(c.celda),c.paralelo,es(c.relacion,'%.1f'),es(c.tope_kW,'%.0f')); end, estado.Text = ['Tu auto: ' m];
    end
    function ficha
        a = A.ficha; o = H.ficha; pone(1,[es(a.t75,'%.2f') ' s'],o.t75-a.t75,'s más rápido','s más lento','%.2f'); pone(2,[es(a.autocross,'%.2f') ' s'],o.autocross-a.autocross,'s más rápido','s más lento','%.2f'); pone(3,[es(a.vmax,'%.0f') ' km/h'],a.vmax-o.vmax,'km/h más','km/h menos','%.0f');
        if a.termina, F(4).v.Text = ['Le sobra ' es(a.queda,'%.0f') ' %']; else, F(4).v.Text = ['Llega al km ' es(a.km,'%.1f')]; end, F(4).v.FontSize = 17; d = a.km-o.km; if abs(d) < .05, F(4).d.Text = 'Igual que hoy'; F(4).d.FontColor = K.suave; else, pone(4,F(4).v.Text,d,'km más que hoy','km menos que hoy','%.1f'); end
        pone(5,['Suben ' es(a.dT,'%.0f') ' °C'],0,'','','%.0f'); ok = 25+a.dT <= 60; F(5).v.FontSize = 18; F(5).d.Text = sprintf('%s °C sin ventilar, tope 60',es(25+a.dT,'%.0f')); if ok, F(5).d.FontColor = K.bien; else, F(5).d.FontColor = K.mal; end
        pone(6,[es(a.masa,'%.0f') ' kg'],o.masa-a.masa,'kg menos','kg más','%.0f');
    end
    function pone(k, v, d, bueno, malo, fmt)
        F(k).v.Text = v; if abs(d) < 0.5*10^-str2double(fmt(3)), F(k).d.Text = 'Igual que hoy'; F(k).d.FontColor = K.suave; elseif d > 0, F(k).d.Text = [es(d,fmt) ' ' bueno]; F(k).d.FontColor = K.bien; else, F(k).d.Text = [es(-d,fmt) ' ' malo]; F(k).d.FontColor = K.mal; end
    end
    function buscar
        u = uiprogressdlg(fig,'Title','Endurance','Message','Buscando con qué potencia alcanza la batería para 22 km...','Indeterminate','on'); P = esus_params('trans.relacion',c.relacion,'auto.masa',c.masa,'aero.Cl_abajo',c.Cl,'aero.Cd',c.Cd); R = ajusta_tope(c.celda,100,c.paralelo,struct('P',P,'mu_y',c.agarre*1.25/1.5,'mapas',{A.mapas})); close(u);
        if isempty(R), uialert(fig,'Esta batería no termina los 22 km ni con la potencia al mínimo. Prueba con más celdas en paralelo.','No alcanza','Icon','warning'); return, end, c.tope_kW = max(10,floor(R.tope_kW)); ver = 'bateria'; fijar(c);
    end
    % ------------------------------------------------------------ graficos
    function grafico(cual)
        ver = cual; for k = 1:3, marca(bC(k),strcmp(op{k,1},cual)); end, if isempty(A), return, end, cla(gx,'reset'); hold(gx,'on'); igual = isequal(c,hoy); lin = @(x,y,col,nm) plot(gx,x,y,'Color',col,'LineWidth',1.8,'DisplayName',nm);
        switch cual
            case 'autocross'
                lin(H.autocross.s,3.6*H.autocross.v,K.azul,'E14 de hoy'); xlabel(gx,'Distancia [m]'); ylabel(gx,'Velocidad [km/h]'); tx = sprintf('Una vuelta de autocross: %s s.',es(H.ficha.autocross,'%.2f'));
                if ~igual, lin(A.autocross.s,3.6*A.autocross.v,K.rojo,'Tu auto'); d = H.autocross.t-A.autocross.t; v = round(50/(A.autocross.s(2)-A.autocross.s(1))); z = d(1+v:end)-d(1:end-v); [~,i] = max(abs(z)); pal = {'pierdes','ganas'}; tx = sprintf('Donde más %s es entre los metros %.0f y %.0f: %s s.',pal{1+(z(i) > 0)},A.autocross.s(i),A.autocross.s(i+v),es(abs(z(i)),'%.2f')); if max(abs(d)) < .005, tx = 'En autocross da lo mismo que hoy.'; end, end
            case 'motor'
                r = A.M.w*30/pi; lin(r,H.M.Tmax,K.azul,'E14 de hoy'); if ~igual, lin(r,A.M.Tmax,K.rojo,'Tu auto'); end, xlabel(gx,'Vueltas por minuto'); ylabel(gx,'Torque máximo [N·m]'); ylim(gx,[0 200]); nl = {'la corriente del Bamocar','el límite de potencia','la corriente de la batería','el voltaje de la batería'}; l = A.f.lim; i = find(diff([0; l]) ~= 0); i(diff([i; numel(l)+1]) < 4) = []; i = i([true; diff(l(i)) ~= 0]); tx = ['Manda ' nl{l(i(1))}]; for k = 2:numel(i), tx = sprintf('%s; desde %.0f rpm, %s',tx,r(i(k)),nl{l(i(k))}); end, tx = [tx '.'];
            case 'bateria'
                e = @(X) deal([0; min(22,X.tabla.vuelta*X.km_vuelta); X.ficha.km],[100; 100*X.tabla.carga; X.ficha.queda]); [x,y] = e(H); p = lin(x,y,K.azul,'E14 de hoy'); p.Marker = 'o'; if ~igual, [x,y] = e(A); p = lin(x,y,K.rojo,'Tu auto'); p.Marker = 'o'; end, xlabel(gx,'Distancia [km]'); ylabel(gx,'Carga que queda [%]'); xlim(gx,[0 22]); ylim(gx,[0 100]);
                if A.ficha.termina, tx = sprintf('Termina los 22 km en %s minutos con %s %% de carga.',es(A.ficha.t22,'%.1f'),es(A.ficha.queda,'%.0f')); else, tx = sprintf('Se queda en el km %s. Limita la potencia o agrega celdas.',es(A.ficha.km,'%.1f')); end
        end
        set(gx,'Color',K.panel,'XColor',K.suave,'YColor',K.suave,'GridColor',K.suave,'GridAlpha',.18,'Box','off','FontSize',11,'FontName',fuente,'XGrid','on','YGrid','on'); gx.Toolbar = []; if ~igual, legend(gx,'Orientation','horizontal','Position',[.28 .925 .5 .06],'TextColor',K.texto,'Box','off','FontSize',11); end, frase.Text = tx;
    end
    % ------------------------------------------------------------ Simulink
    function si = cargado
        si = bdIsLoaded('sm_car') && evalin('base','exist(''Vehicle'',''var'')'); if si, return, end
        r = uiconfirm(fig,'Falta cargar el auto completo en Simulink. Demora entre 2 y 6 minutos y MATLAB queda ocupado.','Cargar el E14','Options',{'Cargar','Ahora no'}); if ~strcmp(r,'Cargar'), return, end
        u = uiprogressdlg(fig,'Title','Cargando el E14','Message','Entre 2 y 6 minutos. La primera vez es la más lenta.','Indeterminate','on'); drawnow; try iniciar auto; si = true; catch e, uialert(fig,e.message,'No se pudo cargar'); end, close(u);
    end
    function elegir(k)
        parte = k; for i = 1:numel(L), marca(bP(i),i == k); if i ~= k, bP(i).FontColor = K.texto; end, end
        if ~cargado, aviso.Text = 'El auto completo no está cargado.'; set([bA bM bR],'Enable','off'); return, end, set([bA bM bR],'Enable','on'); u = uiprogressdlg(fig,'Title',L(k).titulo,'Message','Sacando el diagrama del modelo...','Indeterminate','on'); drawnow; dibujar(L(k).ruta); close(u); situacion;
    end
    function dibujar(ruta)
        D = diagrama_e14(ruta); I = D.I; if strcmp(ruta,'sm_car') && D.calzan                      % la portada trae una tabla del ejemplo de MathWorks que no es del E14
            for z = round(D.notas)', I(max(1,z(2)-6):min(end,z(4)+6),max(1,z(1)-6):min(end,z(3)+6),:) = 255; end, z = vertcat(D.b.caja); I = I(1:min(end,round(max(z(:,4))+60)),:,:);
        end
        z = getpixelposition(pz); f = max([1 size(I,2)/z(3) size(I,1)/(z(4)-34)]); alza = round(34*f); I = [255*ones(alza,size(I,2),3,'uint8'); I]; [J,e] = deal(achica(I,f/(get(groot,'ScreenPixelsPerInch')/96)),f);
        cla(dx); image(dx,'XData',[1 size(I,2)],'YData',[1 size(I,1)],'CData',J,'Interpolation','bilinear'); axis(dx,'image','off'); hold(dx,'on'); dx.YDir = 'reverse'; if ~D.calzan, return, end, v = valores;
        for i = 1:numel(D.b)
            z = D.b(i).caja + [0 alza 0 alza]; patch(dx,z([1 3 3 1]),z([2 2 4 4]),K.rojo,'FaceAlpha',.01,'EdgeColor','none','ButtonDownFcn',@(~,~) abrir(D.b(i).ruta)); m = strcmp(v(:,1),D.b(i).nombre);
            if any(m), text(dx,(z(1)+z(3))/2,z(2)-4*e,v{find(m,1),2},'Color','w','BackgroundColor',K.rojo,'FontSize',11,'FontWeight','bold','FontName',fuente,'HorizontalAlignment','center','VerticalAlignment','bottom','Margin',3,'PickableParts','none'); end
        end
    end
    function v = valores
        P = A.P; [~,i] = max(A.M.Tmax.*A.M.w); v = {'Vehicle',[es(A.masa,'%.0f') ' kg'];'Power',[es(max(A.M.Tmax),'%.0f') ' N·m'];'Driveline',[es(c.relacion,'%.1f') ' a 1'];'Pack 100S1P',sprintf('%s V, %s Ah',es(A.Voc,'%.0f'),es(c.paralelo*A.celda.Ah,'%.1f'));'EMRAX 228 + Bamocar D3',sprintf('%s N·m, %s kW',es(max(A.M.Tmax),'%.0f'),es(A.M.Tmax(i)*A.M.w(i)/1e3,'%.0f')); ...
            'VCU E14',['límite ' es(c.tope_kW,'%.0f') ' kW'];'Auxiliares 12 V',[es(P.elec.P_aux,'%.0f') ' W'];'Battery',sprintf('%s 100S%dP, %s mohm',c.celda,c.paralelo,es(1e3*P.bat.R_pack,'%.0f'));'Limite 80 kW',[es(c.tope_kW,'%.0f') ' kW'];'Cadena 520',[es(c.relacion,'%.1f') ' a 1'];'Drexler',['precarga ' es(P.trans.precarga,'%.1f') ' N·m']};
    end
    function situacion
        V = evalin('base','Vehicle'); bR.Enable = 'off';                                   % Vehicle manda: cada bloque elige su variante leyendola de ahi
        if ~strcmp(V.Powertrain.Power.class.Value,'E14_Emrax_Bamocar'), puesto = []; aviso.Text = 'Simulink tiene activo el auto de ejemplo de MathWorks. Pasa el tuyo para volver al E14.'; aviso.FontColor = K.mal;
        elseif ~isempty(puesto) && isequal(puesto.config_garaje,c) && isequaln(puesto.V,V), aviso.Text = 'Simulink tiene este mismo auto. Pincha un bloque para abrirlo.'; aviso.FontColor = K.bien; bR.Enable = 'on';
        else, aviso.Text = 'Los valores en rojo son de tu garaje. Para que Simulink use este mismo auto, pásalo.'; aviso.FontColor = K.texto; end
    end
    function pasar
        u = uiprogressdlg(fig,'Title','Pasando tu auto a Simulink','Message','Batería, cadena, potencia, peso y aerodinámica...','Indeterminate','on'); drawnow
        try puesto = cambiar_e14(rmfield(c,'agarre')); puesto.config_garaje = c; puesto.V = evalin('base','Vehicle'); resul.Text = 'Listo para correr.'; if c.agarre ~= hoy.agarre, resul.Text = 'Listo. El agarre no pasa: Simulink usa el archivo del neumático.'; end, catch e, uialert(fig,e.message,'No se pudo pasar'); end, dibujar(L(parte).ruta); close(u); situacion;
    end
    function correr
        u = uiprogressdlg(fig,'Title','75 m a fondo en Simulink','Message','Entre 1 y 5 minutos. La primera vez es la más lenta.','Indeterminate','on'); drawnow
        try r = correr_e14('garaje',puesto.tfin); if isnan(r.t75), resul.Text = 'No alcanzó a recorrer los 75 m.'; else, resul.Text = sprintf('75 m en %s s en Simulink. El garaje calculó %s s.',es(r.t75-.5,'%.2f'),es(A.ficha.t75,'%.2f')); end, catch e, uialert(fig,e.message,'La simulación falló'); end, close(u);
    end
    function abrir(ruta)
        s = ruta; if contains(s,'/') && ~strcmp(get_param(s,'BlockType'),'SubSystem'), s = get_param(s,'Parent'); end, open_system(s,'force'); try set_param(s,'ZoomFactor','FitSystem'); catch, end, if ~strcmp(s,ruta), try set_param(ruta,'Selected','on'); catch, end, end
    end
    function escena(ax)
        hold(ax,'on'); axis(ax,'off'); a = linspace(0,2*pi,90)'; patch(ax,-.5+2.1*cos(a),2.1*sin(a),0*a-.004,[.12 .14 .185],'EdgeColor','none','FaceLighting','none'); plot3(ax,-.5+2.1*cos(a),2.1*sin(a),0*a,'Color',K.rojo,'LineWidth',1.6); for r = [.7 1.4], plot3(ax,-.5+r*cos(a),r*sin(a),0*a-.002,'Color',[.2 .23 .3]); end
        set(ax,'DataAspectRatio',[1 1 1],'Projection','perspective','Clipping','off','XLim',[-2.6 1.6],'YLim',[-2.1 2.1],'ZLim',[-.01 1.3],'Color','none'); light(ax,'Position',[2 -3 4]); light(ax,'Position',[-3 2 2],'Color',[.45 .5 .65]); light(ax,'Position',[3 3 1],'Color',[.35 .3 .3]); view(ax,38,16); camva(ax,7.6); camtarget(ax,[-.55 0 .22]); axis(ax,'vis3d'); ax.Toolbar = []; ax.Interactions = [rotateInteraction zoomInteraction];
    end
end
function J = achica(I, f)                                              % promedia los pixeles, para que las lineas finas no desaparezcan al achicar
if f <= 1, J = I; return, end, n = size(I); m = max(1,floor(n(1:2)/f)); A = peso(n(1),m(1)); B = peso(n(2),m(2))'; J = zeros([m 3],'uint8');
for c = 1:3, J(:,:,c) = uint8(255-1.35*(A*(255-double(I(:,:,c)))*B)); end
end
function A = peso(n, m), e = n/m; a = (0:m-1)'*e; j = floor(a)+(1:ceil(e)+1); w = max(0,min(a+e,j)-max(a,j-1))/e; k = repmat((1:m)',1,size(j,2)); i = j <= n; A = sparse(k(i),j(i),w(i),m,n); end
function t = es(x, fmt), t = strrep(sprintf(fmt,x),'.',','); end
