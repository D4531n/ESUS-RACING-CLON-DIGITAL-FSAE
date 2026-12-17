function A = auto_juego(c, completo)
%AUTO_JUEGO  Arma un auto para el juego con las mismas funciones del clon. No tiene numeros propios del auto.
%   A = auto_juego            el E14 de hoy
%   A = auto_juego(c)         c puede traer: celda, paralelo, relacion, tope_kW, masa, agarre, Cl, Cd
%   A = auto_juego(c,true)    ademas calcula la ficha: 75 m, autocross, velocidad maxima y los 22 km
%   Se corre con el pack recien cargado. El cambio de peso por el pack sale de endurance_e14.
persistent mapas
P0 = esus_params; hoy = struct('celda','MELASTA','paralelo',1,'relacion',P0.trans.relacion,'tope_kW',80,'masa',P0.auto.masa,'agarre',P0.rueda.mu_y,'Cl',P0.aero.Cl_abajo,'Cd',P0.aero.Cd);
if nargin < 1 || isempty(c), c = struct; end, f = fieldnames(c); for k = 1:numel(f), hoy.(f{k}) = c.(f{k}); end, c = hoy;
P = esus_params('trans.relacion',c.relacion,'auto.masa',c.masa,'rueda.mu_x',c.agarre,'rueda.mu_y',c.agarre,'aero.Cl_abajo',c.Cl,'aero.Cd',c.Cd);
S = 100; op = struct('P',P,'tope',c.tope_kW*1e3,'mu_y',c.agarre*1.25/1.5);                       % en endurance el clon usa 1,25 de agarre cuando la ficha dice 1,5
k = sprintf('%s_%d',c.celda,c.paralelo); if isempty(mapas), mapas = struct; end, if isfield(mapas,k), op.mapas = mapas.(k); end   % los mapas del motor solo dependen del pack
if nargin < 2, op.km = 0.5; end, R = endurance_e14(c.celda,S,c.paralelo,op); mapas.(k) = R.mapas;
Q = celdas_e14; q = Q.(c.celda); P = R.P_auto; P.rueda.mu_y = c.agarre; P.ctrl.P_tope = c.tope_kW*1e3; P.bat.R_pack = S/c.paralelo*q.R(end) + 0.04; Voc = S*q.ocv(end); M = esus_motor(P,Voc);
A = struct('c',c,'P',P,'M',M,'Voc',Voc,'celda',q,'S',S,'masa',P.auto.masa,'kWh_pack',R.kWh_pack,'kg_celdas',R.kg_celdas);

% Constantes que usa paso_manejo, las mismas de esus_vuelta
r = P.rueda; G = P.trans.relacion; m = P.auto.masa; z = 0.5*P.aero.rho*P.aero.area;
A.f = struct('m',m,'g',9.81,'mef',m+(4*r.inercia+P.motor.inercia*G^2)/r.radio^2,'fd',P.auto.frac_trasera,'hL',P.auto.h_cg/P.auto.batalla,'G',G,'eta',P.trans.eficiencia,'r',r.radio,'mux',r.mu_x,'muy',r.mu_y,'Crr',r.Crr, ...
    'qD',z*P.aero.Cd,'qL',z*P.aero.Cl_abajo,'vmax',P.motor.n_max*pi/30/G*r.radio,'w1',M.w(1),'dw',M.w(2)-M.w(1),'nw',numel(M.w),'Tmax',M.Tmax,'PbatL',M.PbatL,'PdcL',M.PdcL,'dT',M.Tg(2),'nT',numel(M.Tg), ...
    'vacio',P.elec.P_aux+P.inv.perd_fija,'pl',P.motor.perd_lineal,'pc',P.motor.perd_cuad,'Voc',Voc,'As',3600*c.paralelo*q.Ah,'Rc',q.R(end)/c.paralelo^2/(q.kg*P.termico.cp_celda));
% Que limita el torque maximo a cada velocidad: 1 corriente del Bamocar, 2 tope de potencia, 3 corriente del pack, 4 voltaje
pm = zeros(numel(M.w),1); for i = 1:numel(pm), pm(i) = interp1(M.Tg,M.PdcL(i,:),min(M.Tmax(i),M.Tg(end))); end
Imax = min(P.inv.I_pico/sqrt(2),P.motor.I_pico); lim = 4*ones(size(pm)); lim(pm./M.Vdc > 0.985*P.bat.I_pico) = 3; lim(pm > 0.985*min(P.regla.P_max,P.ctrl.P_tope)) = 2; lim(M.I > 0.995*Imax) = 1; A.f.lim = lim;
if nargin < 2 || ~completo, return, end

a = esus_vuelta(P,M,esus_pista('aceleracion_75m',0.5)); b = esus_vuelta(P,M,esus_pista('autocross_brasil_2019',0.5));
v = M.w*r.radio/G; F = M.Tmax*G*P.trans.eficiencia/r.radio - z*P.aero.Cd*v.^2 - r.Crr*(m*9.81+z*P.aero.Cl_abajo*v.^2); i = find(F > 0,1,'last');
A.ficha = struct('t75',a.t,'autocross',b.t,'vmax',3.6*v(max([i 1])),'km',R.km,'termina',R.termina,'queda',100*R.z_fin*R.termina,'t22',R.t_min,'dT',R.dT,'masa',m); A.autocross = struct('s',b.s,'v',b.v,'t',[0; cumsum(b.dt)]); A.tabla = R.tabla; A.km_vuelta = R.largo/1e3; A.mapas = R.mapas;
end
