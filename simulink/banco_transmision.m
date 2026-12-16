function [r, peor] = banco_transmision(krampa)
% Prueba 5: la variante de transmision real del modelo, sola. Torque impuesto en el motor y giro impuesto en cada rueda.
if nargin < 1, krampa = 0.3; end
m = 'banco_transmision_e14'; if bdIsLoaded(m), close_system(m,0); end
new_system(m); V = evalin('base','Vehicle'); V.Powertrain.Driveline.E14.k_rampa = krampa; assignin('base','Driveline',V.Powertrain.Driveline); E = V.Powertrain.Driveline.E14;
d = 'sm_car/Vehicle/Vehicle/Powertrain/Driveline/E14 Cadena Drexler'; add_block(d,[m '/Tren'],'Position',[400 100 560 300]);
Tm = [174.6 174.6 174.6 50 -30 100]; wI = [50 48 50 60 50 30]; wD = [48 50 50 50 48 30.01]; n = numel(Tm); h = 2; e = 0.05; t = [0 reshape([(0:n-1)*h+e; (1:n)*h],1,[])]';
s = @(x) [t [x(1) repelem(x,2)]']; assignin('base','bT',s(Tm)); assignin('base','bI',s(wI)); assignin('base','bD',s(wD));
H = @(b) get_param([m '/' b],'PortHandles'); L = @(a,b) add_line(m,a,b,'autorouting','smart'); A = @(b,q,p,varargin) add_block(b,[m '/' q],'Position',p,varargin{:});
A([d '/Simscape Bus'],'ejes',[330 40 335 130]); A('nesl_utility/Solver Configuration','solver',[200 10 240 40]); A('fl_lib/Mechanical/Rotational Elements/Mechanical Rotational Reference','tierra',[240 400 260 420]);
for q = {'T','bT',100;'I','bI',200;'D','bD',300}'
    A('simulink/Sources/From Workspace',['dato ' q{1}],[20 q{3} 80 q{3}+24],'VariableName',q{2}); u = 'rad/s'; b = 'fl_lib/Mechanical/Mechanical Sources/Ideal Angular Velocity Source'; if q{1}=='T', u = 'N*m'; b = 'fl_lib/Mechanical/Mechanical Sources/Ideal Torque Source'; end
    A('nesl_utility/Simulink-PS Converter',['a fisico ' q{1}],[110 q{3} 140 q{3}+24],'Unit',u,'FilteringAndDerivatives','filter','InputFilterTimeConstant','0.002'); A(b,['fuente ' q{1}],[180 q{3} 220 q{3}+40]);
    x = H(['dato ' q{1}]); y = H(['a fisico ' q{1}]); z = H(['fuente ' q{1}]); g = H('tierra'); L(x.Outport,y.Inport); L(y.RConn(1),z.RConn(1)); L(z.RConn(2),g.LConn(1));
end
T = H('Tren'); J = H('ejes'); K = H('solver'); F = H('fuente T'); L(F.LConn(1),J.LConn(4)); L(J.RConn(1),lado(m,'Tren','Shafts')); L(K.RConn(1),F.LConn(1));
for q = {'I','L2';'D','R2'}'
    A([d '/ShaftL2/Simscape Bus B'],['rueda ' q{1}],[300 200+60*(q{1}=='D') 305 240+60*(q{1}=='D')]); B = H(['rueda ' q{1}]); F = H(['fuente ' q{1}]); L(F.LConn(1),B.LConn(2)); L(B.RConn(1),lado(m,'Tren',q{2}));
    A([d '/ShaftL2/Simscape Bus B'],['delantera ' q{1}],[360 200+60*(q{1}=='D') 365 240+60*(q{1}=='D')]); B = H(['delantera ' q{1}]); L(F.LConn(1),B.LConn(2)); L(B.RConn(1),lado(m,'Tren',[q{2}(1) '1']));   % ruedas de adelante: deben dar torque cero
end
N = H(getfield(get(A('simulink/Sources/Constant','nada',[300 320 320 340],'Value','0')),'Name')); L(N.Outport,T.Inport(1)); %#ok
o = H(getfield(get(A('simulink/Sinks/Out1','sal',[640 170 670 184])),'Name')); L(T.Outport(1),o.Inport); set_param(T.Outport(1),'DataLogging','on','DataLoggingName','OutD','DataLoggingNameMode','Custom'); %#ok
set_param(m,'Solver','ode23t','StopTime',num2str(n*h),'RelTol','1e-7','AbsTol','1e-7','MaxStep','5e-3','SignalLogging','on','SignalLoggingName','lg','ReturnWorkspaceOutputs','on');
so = sim(m); O = so.lg.get('OutD').Values; ti = (1:n)'*h-0.005; g = @(q) interp1(q.Time,squeeze(q.Data),ti);
r1 = max(abs([g(O.MDriveshaftL1); g(O.MDriveshaftR1)])); TI = g(O.MDriveshaftL2); TD = g(O.MDriveshaftR2); Q = g(O.Drexler.calor); Tm = Tm'; wI = wI'; wD = wD'; wm = E.G*(wI+wD)/2;
Te = E.G*E.eta*Tm; Te(Tm<0) = E.G*Tm(Tm<0)/E.eta; k = krampa*ones(size(Te)); k(Te<0) = E.k_rampa_fren; Tf = (E.T_precarga+k.*abs(Te)).*tanh((wI-wD)/0.2); cad = abs(Tm.*wm-Te.*(wI+wD)/2);
r = table(Tm,wI,wD,TI,TD,Te/2-Tf,Te/2+Tf,Q,Tm.*wm-TI.*wI-TD.*wD-Q-cad,'VariableNames',{'Tmotor','w_izq','w_der','T_izq','T_der','papel_izq','papel_der','calor_Drexler','descuadre_W'});
peor = [max(abs([TI-r.papel_izq; TD-r.papel_der])) max(abs(r.descuadre_W)) min(Q) r1]; f = fileparts(mfilename('fullpath')); save_system(m,fullfile(f,[m '.slx'])); writetable(r,fullfile(f,'resultados',sprintf('p5_banco_k%g.csv',krampa)));
end
function p = lado(m,b,n)
% puerto fisico de un subsistema, por el nombre del bloque de conexion que tiene adentro
q = find_system([m '/' b],'SearchDepth',1,'LookUnderMasks','all','BlockType','PMIOPort'); s = cellfun(@(x) get_param(x,'Side'),q,'uni',0); k = cellfun(@(x) str2double(get_param(x,'Port')),q); i = find(strcmp(get_param(q,'Name'),n));
h = get_param([m '/' b],'PortHandles'); pos = sum(strcmp(s,s{i}) & k <= k(i)); if strcmp(s{i},'Left'), p = h.LConn(pos); else, p = h.RConn(pos); end
end
