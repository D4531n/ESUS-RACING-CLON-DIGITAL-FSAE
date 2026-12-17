function t = tablas_e14(P)
%TABLAS_E14  Torque maximo y corriente de fase del EMRAX 228 MV + Bamocar segun velocidad y voltaje EN BORNES.
% Mismas ecuaciones de nivel1/esus_motor.m; aqui la caida del pack no entra, porque el pack es otro bloque.
% Calcularlas toma cerca de 1 minuto. Por eso se guardan en tablas_e14.mat, con los datos y el codigo de los que salieron: si algo de eso cambia, se calculan de nuevo.
persistent g, aqui = fileparts(mfilename('fullpath')); leer = @(f) erase(fileread(f),char(13)); d = {P.motor,P.inv,P.ctrl.debilita,leer(fullfile(aqui,'tablas_e14.m')),leer(fullfile(aqui,'..','nivel1','esus_motor.m'))};
if ~isempty(g) && isequaln(g.d,d), t = g.t; return, end, f = fullfile(aqui,'tablas_e14.mat'); if isfile(f), g = load(f); if isequaln(g.d,d), t = g.t; return, end, end
t = calcular(P); g = struct('d',{d},'t',t); try save(f,'-struct','g'); catch, end                     % sin permiso para escribir solo se pierde el ahorro
end
function t = calcular(P)
m = P.motor; pp = m.pares; r2 = sqrt(2); Vs = @(V) P.inv.modulacion*V/sqrt(3);
M = esus_motor(P); psi = M.psi; Rs = M.Rs; L = M.L_ef; k0 = m.kT_nominal; sat = max((k0*m.I_pico-m.T_pico)/m.I_pico^2,0);
Imax = min(P.inv.I_pico, m.I_pico*r2); ID = -linspace(0,Imax,1601); if ~P.ctrl.debilita, ID = 0; end
rpm = [0 50:50:m.n_max]; t.w = rpm*pi/30; t.V = 200:15:425; t.x = linspace(0,1,21);
t.Tm = zeros(numel(t.w),numel(t.V)); t.I = zeros(numel(t.w),numel(t.x),numel(t.V));
for a = 1:numel(t.w)
    we = pp*t.w(a); A = Rs^2+(we*L)^2; B = 2*Rs*we*psi;
    for b = 1:numel(t.V)
        C = (Rs*ID).^2+(we*(L*ID+psi)).^2-Vs(t.V(b))^2; D = B^2-4*A*C; iqv = (-B+sqrt(max(D,0)))/(2*A); iqv(D<0) = -1;
        iq = min(sqrt(max(Imax^2-ID.^2,0)),iqv); I = hypot(ID,iq)/r2; T = (k0-sat*I).*iq/r2; T(iq<=0) = 0; Tm = max(T); t.Tm(a,b) = Tm;
        for c = 1:numel(t.x)
            q = t.x(c)*Tm*r2/k0*ones(size(ID)); for n = 1:12, q = t.x(c)*Tm*r2./(k0-sat*hypot(ID,q)/r2); end
            J = hypot(ID,q)/r2; J(q > iqv+1e-6*(1+iqv) | hypot(ID,q) > Imax*1.0005) = inf; J = min(J);
            if isinf(J), J = Imax/r2; end
            t.I(a,c,b) = J;
        end
    end
end
t.w(end+1) = (m.n_max+100)*pi/30; t.Tm(end+1,:) = 0; t.I(end+1,:,:) = t.I(end,:,:);      % corte sobre la velocidad maxima
t.Rs = Rs;
end
