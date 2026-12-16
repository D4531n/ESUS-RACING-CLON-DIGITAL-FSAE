function M = motor_fuerza_bruta(P, Voc)
%MOTOR_FUERZA_BRUTA  Metodo antiguo de esus_motor: prueba 65 000 pares de corriente a cada velocidad. Se guarda solo para contrastar el metodo rapido.
%   M = esus_motor(P)        con el pack a voltaje nominal (370 V)
%   M = esus_motor(P,Voc)    con otro voltaje en vacio
%   M.w [rad/s], M.Tmax [Nm], M.Tg + M.Pbat (mapa de potencia de bateria, W, incluye la caida interna)
%
%   Modelo dq promediado con iman constante. La inductancia NO es la de la hoja (76 uH): con esa el
%   motor llegaria a 124 kW con bastante menos que los 630 V que pide el fabricante. Se usa la efectiva
%   que reproduce los dos KV con carga (12,05 y 8,68 rpm/Vdc). M.L_ef y M.chequeo muestran el calce.
m = P.motor; inv = P.inv; pp = m.pares; r2 = sqrt(2);
if nargin < 2, Voc = P.bat.serie*P.bat.V_nominal; end
psi = m.Ke*r2/sqrt(3)/(pi/30*pp);                       % flujo por fase [Wb] desde la constante de voltaje
Rs  = m.Rs*(1 + 0.00393*(m.T_bobinado-25));
sat = (m.kT_nominal*m.I_pico - m.T_pico)/m.I_pico^2;    % saturacion: 0,64 a baja corriente y T_pico con I_pico
sat = max(sat,0); kT = @(I) m.kT_nominal - sat*I;       % I en Arms

% Inductancia efectiva: despejada de los KV con carga, con id = 0 (asi define el KV el fabricante)
I_kv = [m.I_continua m.I_pico]; kv = [m.KV_nominal m.KV_pico]; V0 = 370; L = zeros(1,2);
for k = 1:2
    we = pp*kv(k)*V0*pi/30; Vs = inv.modulacion*V0/sqrt(3); iq = I_kv(k)*r2;
    L(k) = sqrt(Vs^2 - (we*psi + m.Rs*iq)^2)/(we*iq);
end
Lef = mean(L);

% Nube de corrientes permitidas por el inversor
Imax = min(inv.I_pico, m.I_pico*r2);
[ID,IQ] = meshgrid(0:-4:-Imax, 0:1:Imax); ok = hypot(ID,IQ) <= Imax & (ID == 0 | P.ctrl.debilita > 0); ID = ID(ok); IQ = IQ(ok);
Ir = hypot(ID,IQ)/r2; Te = kT(Ir).*IQ/r2;
w = (50:50:m.n_max)'*pi/30; Tg = (0:2:240)'; nT = numel(Tg);
Tmax = zeros(size(w)); Iop = Tmax; Vop = Tmax; Pbat = nan(numel(w),nT); Pdc_m = Pbat;
Vmin = P.bat.serie*P.bat.V_min; cap = min(P.regla.P_max, P.ctrl.P_tope);
for k = 1:numel(w)
    we = pp*w(k);
    Vs = hypot(Rs*ID - we*Lef*IQ, Rs*IQ + we*(Lef*ID + psi));
    Pdc = Te*w(k) + 3*Rs*Ir.^2 + m.perd_lineal*w(k) + m.perd_cuad*w(k)^2 + inv.perd_fija + inv.perd_lineal*Ir + P.elec.P_aux;
    D = Voc^2 - 4*P.bat.R_pack*Pdc; Vdc = (Voc + sqrt(max(D,0)))/2; Ib = Pdc./Vdc;
    g = D > 0 & Vdc >= Vmin & Ib <= P.bat.I_pico & Pdc <= cap & Vs <= inv.modulacion*Vdc/sqrt(3);
    if ~any(g), continue, end
    tg = Te(g); pg = Pdc(g) + P.bat.R_pack*Ib(g).^2; pd = Pdc(g); ig = Ir(g); vg = Vdc(g);
    [Tmax(k),j] = max(tg); Iop(k) = ig(j); Vop(k) = vg(j);
    b = min(nT, floor(tg/2)+1);                          % punto de menor consumo en cada franja de torque
    q = accumarray(b, pg, [nT 1], @min, NaN); Pbat(k,:) = q; Pdc_m(k,:) = accumarray(b, pd, [nT 1], @min, NaN);
end
M = struct('w',w,'Tmax',Tmax,'I',Iop,'Vdc',Vop,'Tg',Tg+1,'Pbat',Pbat,'Pdc',Pdc_m,'Voc',Voc,'psi',psi,'L_ef',Lef,'L_kv',L,'Rs',Rs,'kT',kT);
M.T  = @(x) interp1(w,Tmax,min(max(x,w(1)),w(end)));
M.Pmec = max(Tmax.*w);
% Comprobacion independiente: voltaje que necesita el modelo para la potencia pico de la hoja (630 V a 5500 rpm)
we = pp*5500*pi/30; iq = m.I_pico*r2; M.chequeo.V_potencia_pico = sqrt(3)/inv.modulacion*hypot(we*Lef*iq, m.Rs*iq + we*psi);
M.chequeo.V_con_L_hoja = sqrt(3)/inv.modulacion*hypot(we*m.L_hoja*iq, m.Rs*iq + we*psi);
end
