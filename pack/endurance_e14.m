function R = endurance_e14(celda, S, Pn, op)
%ENDURANCE_E14  22 km vuelta a vuelta con un pack dado. El pack se descarga, su voltaje baja y con eso el motor puede dar menos.
%   R = endurance_e14('P50B',100,4)                      a fondo
%   R = endurance_e14('P50B',100,4,struct('tope',20e3))  con tope de potencia en la salida del pack [W]
%   Opciones: op.pista, op.mu_y (agarre en curva), op.reserva, op.km, op.armado ([LiPo nuevo] kg de modulo por kg de celda),
%             op.Rc (conexiones, ohm), op.P (datos del auto, de esus_params), op.mapas (los R.mapas de otra corrida con el mismo pack: no los recalcula)
%   Resultados: R.km, R.termina, R.kWh, R.t_min, R.z_fin, R.dT y R.tabla (una fila por vuelta)
if nargin < 4, op = struct; end
d = struct('tope',80e3,'pista','endurance_michigan_2019','mu_y',1.25,'reserva',0.10,'km',22,'armado',[1.10 1.25],'Rc',0.04,'P',[],'mapas',[]); f = fieldnames(op); for k = 1:numel(f), d.(f{k}) = op.(f{k}); end
if isempty(d.P), d.P = esus_params; end
Q = celdas_e14; c = Q.(celda); old = Q.MELASTA; P = d.P; P.rueda.mu_y = d.mu_y; kg = c.kg*S*Pn; arm = d.armado(1+~strcmp(celda,'MELASTA'));
P.auto.masa = P.auto.masa + kg*arm - old.kg*100*d.armado(1);                                  % sale el pack LiPo, entra este
P.bat.serie = S; P.bat.V_nominal = c.Wh/c.Ah_tip; P.bat.V_max = c.Vmax; P.bat.V_min = c.Vmin+0.2; P.bat.I_pico = min(420,c.I_cont*Pn); P.ctrl.P_tope = 80e3;
pst = esus_pista(d.pista,0.5); nv = ceil(d.km*1e3/pst.largo); z = 1; T = zeros(nv,9); tr = []; heat = 0; zs = [1 .9 .8 .7 .6 .5 .4 .3 .2 .1 .03];
M = d.mapas; if isempty(M), M = cell(1,numel(zs)); end, N = cell(size(M));                    % M: mapas del pack; N: los mismos ya recortados al tope
rec = 0; t = 0; ok = true; E = 0; n = 0; v0 = 8;
while n < nv
    largo = min(pst.largo, d.km*1e3-rec); if largo < 1, break, end, fr = largo/pst.largo;
    V = S*interp1(c.z,c.ocv,z); [~,j] = min(abs(zs-z));
    if isempty(M{j}), Pq = P; Pq.bat.R_pack = S/Pn*interp1(c.z,c.R,zs(j))+d.Rc; M{j} = esus_motor(Pq,S*interp1(c.z,c.ocv,zs(j))); end
    if isempty(N{j}), N{j} = recorta(M{j},d.tope); end
    if max(N{j}.Tmax) < 20, ok = false; break, end
    L = esus_vuelta(P,N{j},pst,'cerrada',true,'v0',v0); v0 = L.v(end);
    for it = 1:3, if it > 1, V = S*interp1(c.z,c.ocv,max(0,z-dz/2)); end, I = L.Pbat/V; dz = fr*sum(I.*L.dt)/3600/(Pn*c.Ah); end   % voltaje a mitad de la vuelta
    if z-dz < 0.01, ok = false; rec = rec+largo*max(0,z-0.01)/dz; break, end                  % se queda a mitad de esta vuelta
    n = n+1; z = z-dz; t = t+fr*L.t; E = E+fr*L.E_kWh; rec = rec+largo; heat = heat+fr*sum((I/Pn).^2.*L.dt)*interp1(c.z,c.R,z);
    T(n,:) = [n, L.t, L.E_kWh, z, V, max(L.Pdc)/1e3, max(I), sqrt(sum(I.^2.*L.dt)/L.t), max(L.v)*3.6]; if n == 1, tr = L; end
end
R = struct('celda',celda,'nombre',c.nombre,'S',S,'P',Pn,'celdas',S*Pn,'kg_celdas',kg,'masa_auto',P.auto.masa,'kWh_pack',c.Wh*S*Pn/1e3,'Vmax',S*c.Vmax,'Vnom',S*P.bat.V_nominal,'I_cont',c.I_cont*Pn, ...
    'tope_kW',d.tope/1e3,'termina',ok && rec >= d.km*1e3-1,'km',rec/1e3,'t_min',t/60,'kWh',E,'kWh_km',E/(rec/1e3),'z_fin',z,'dT',heat/(c.kg*P.termico.cp_celda),'largo',pst.largo, ...
    'tabla',array2table(T(1:n,:),'VariableNames',{'vuelta','t_s','kWh','carga','V','kW_max','A_max','A_ef','vmax'}),'traza',tr,'s',pst.s,'kap',pst.kap,'P_auto',P,'mapas',{M});
end
function m = recorta(m, tope)
% baja el torque maximo hasta que la potencia en la salida del pack no pase del tope
if tope >= 80e3, return, end
for k = 1:numel(m.w)
    i = m.Tg <= m.Tmax(k); g = [m.Tg(i); m.Tmax(k)]; p = [m.PdcL(k,i)'; m.PdcL(k,find(~i,1))];  % PdcL guarda en el primer torque imposible la potencia de Tmax
    if numel(p) < numel(g), p(end+1) = p(end); end
    if p(1) >= tope, m.Tmax(k) = 0; elseif p(end) > tope, [p,u] = unique(cummax(p),'stable'); m.Tmax(k) = interp1(p,g(u),tope); end
end
end
