function M = esus_motor(P, Voc)
%ESUS_MOTOR  Lo que puede entregar EMRAX 228 MV + Bamocar 700/400 + pack, y cuanto consume.
%   M = esus_motor(P)        con el pack a voltaje nominal
%   M = esus_motor(P,Voc)    con otro voltaje en vacio
%   M.w [rad/s], M.Tmax [Nm], M.Tg [Nm] y los mapas M.Pbat y M.Pdc [W] (fila = velocidad, columna = torque).
%   Pdc es la potencia en la salida del pack; Pbat suma la perdida dentro del pack. NaN = torque imposible a esa velocidad.
%
%   Modelo dq promediado con iman constante. La inductancia NO es la de la hoja (76 uH): con esa el motor llegaria a
%   124 kW con bastante menos que los 630 V que pide el fabricante. Se usa la efectiva que reproduce los dos KV con
%   carga (12,05 y 8,68 rpm/Vdc). M.L_ef y M.chequeo muestran el calce.
%
%   Metodo: para cada velocidad y cada Iq, el menor |Id| que cabe en el voltaje disponible sale de una ecuacion de segundo
%   grado. El voltaje del pack depende de la potencia, y por eso se repite unas pocas veces. Como las perdidas crecen con la
%   corriente, ese es el punto de menor consumo. pruebas/motor_fuerza_bruta.m lo comprueba probando todas las corrientes.
m = P.motor; inv = P.inv; pp = m.pares; r2 = sqrt(2);
if nargin < 2, Voc = P.bat.serie*P.bat.V_nominal; end
psi = m.Ke*r2/sqrt(3)/(pi/30*pp);                       % flujo por fase [Wb] desde la constante de voltaje
Rs  = m.Rs*(1 + 0.00393*(m.T_bobinado-25));
sat = max((m.kT_nominal*m.I_pico - m.T_pico)/m.I_pico^2, 0); kT = @(I) m.kT_nominal - sat*I;   % 0,64 a baja corriente y T_pico con I_pico; I en Arms

% Inductancia efectiva: despejada de los KV con carga, con id = 0 (asi define el KV el fabricante)
I_kv = [m.I_continua m.I_pico]; kv = [m.KV_nominal m.KV_pico]; V0 = 370; we = pp*kv*V0*pi/30; iq = I_kv*r2;
L = sqrt((inv.modulacion*V0/sqrt(3))^2 - (we*psi + m.Rs*iq).^2)./(we.*iq); Lef = mean(L);

w = (50:50:m.n_max)'*pi/30; Imax = min(inv.I_pico, m.I_pico*r2); IQ = 0:1:Imax; we = pp*w; X = we*Lef; E = we*psi;
Vmin = P.bat.serie*P.bat.V_min; cap = min(P.regla.P_max, P.ctrl.P_tope); Rb = P.bat.R_pack; hierro = m.perd_lineal*w + m.perd_cuad*w.^2 + inv.perd_fija + P.elec.P_aux;
A = Rs^2 + X.^2; B = X.*E; C0 = X.^2.*IQ.^2 + (Rs*IQ + E).^2; Vdc = Voc*ones(numel(w),numel(IQ));
for it = 1:6
    C = C0 - (inv.modulacion*Vdc/sqrt(3)).^2; D = B.^2 - A.*C; ID = min(0, (-B + sqrt(max(D,0)))./A);
    if ~P.ctrl.debilita, ID(:) = 0; end
    Ir = hypot(ID,IQ)/r2; Te = kT(Ir).*IQ/r2; Pdc = Te.*w + 3*Rs*Ir.^2 + inv.perd_lineal*Ir + hierro;
    Q = Voc^2 - 4*Rb*Pdc; Vdc = (Voc + sqrt(max(Q,0)))/2;
end
Ib = Pdc./Vdc; if P.ctrl.debilita, fv = -D./B.^2; else, fv = C./Voc^2; end
G = max(cat(3, Ir*r2/Imax-1, Pdc/cap-1, Ib/P.bat.I_pico-1, 1-Vdc/Vmin, -Q/Voc^2, fv), [], 3);   % <= 0 cumple todos los limites

Tg = (0:2:240)'; nT = numel(Tg); n = numel(w); Z = zeros(n,1); Tmax = Z; Iop = Z; Vop = Z; Pdc_m = nan(n,nT); Pbat = Pdc_m; PL = Pdc_m; PD = Pdc_m;
for k = 1:n
    j = find(G(k,:) > 0, 1) - 1; if isempty(j), j = numel(IQ); end
    if j < 1, continue, end
    t = Te(k,1:j); p = Pdc(k,1:j); b = p + Rb*Ib(k,1:j).^2; a = Ir(k,1:j); v = Vdc(k,1:j);
    if j < numel(IQ)                                     % el limite cae entre dos corrientes: se interpola
        f = -G(k,j)/(G(k,j+1)-G(k,j)); s = @(q) q(k,j) + f*(q(k,j+1)-q(k,j));
        t(end+1) = s(Te); p(end+1) = s(Pdc); b(end+1) = p(end) + Rb*s(Ib)^2; a(end+1) = s(Ir); v(end+1) = s(Vdc); %#ok
    end
    [Tmax(k),i] = max(t); Iop(k) = a(i); Vop(k) = v(i); t = t(1:i); p = p(1:i); b = b(1:i);
    if i < 2, PL(k,:) = b(1); PD(k,:) = p(1); continue, end
    x = min(Tg,Tmax(k)); PL(k,:) = interp1(t,b,x); PD(k,:) = interp1(t,p,x); u = Tg <= Tmax(k); Pbat(k,u) = PL(k,u); Pdc_m(k,u) = PD(k,u);
end
PL = fillmissing(PL,'nearest',1); PD = fillmissing(PD,'nearest',1);                              % sin huecos, para que la vuelta interpole directo
M = struct('w',w,'Tmax',Tmax,'I',Iop,'Vdc',Vop,'Tg',Tg,'Pbat',Pbat,'Pdc',Pdc_m,'PbatL',PL,'PdcL',PD,'Voc',Voc,'psi',psi,'L_ef',Lef,'L_kv',L,'Rs',Rs,'kT',kT);
M.T = @(x) interp1(w,Tmax,min(max(x,w(1)),w(end))); M.Pmec = max(Tmax.*w);
% Comprobacion independiente: voltaje que necesita el modelo para la potencia pico de la hoja (630 V a 5500 rpm)
we = pp*5500*pi/30; iq = m.I_pico*r2; M.chequeo.V_potencia_pico = sqrt(3)/inv.modulacion*hypot(we*Lef*iq, m.Rs*iq + we*psi);
M.chequeo.V_con_L_hoja = sqrt(3)/inv.modulacion*hypot(we*m.L_hoja*iq, m.Rs*iq + we*psi);
end
