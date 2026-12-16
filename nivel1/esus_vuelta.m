function R = esus_vuelta(P, M, pista, varargin)
%ESUS_VUELTA  Vuelta cuasi estatica: acelera hacia adelante, frena hacia atras, elipse de agarre.
%   Opciones:  'modo'    'esus' (reparto real, transferencia longitudinal e inercias) | 'optimumlap' (sus simplificaciones)
%              'v0'      velocidad inicial [m/s]; 'cerrada' true repite hasta que la entrada iguale la salida (1 mm/s)
o = struct('modo','esus','v0',0.01,'cerrada',false);
for k = 1:2:numel(varargin), o.(varargin{k}) = varargin{k+1}; end
a = P.auto; r = P.rueda; G = P.trans.relacion; eta = P.trans.eficiencia; m = a.masa; g = 9.81;
q = 0.5*P.aero.rho*P.aero.area; qD = q*P.aero.Cd; qL = q*P.aero.Cl_abajo;
if strcmp(o.modo,'optimumlap'), fd = 0.5; hL = 0; mef = m;
else, fd = a.frac_trasera; hL = a.h_cg/a.batalla; mef = m + (4*r.inercia + P.motor.inercia*G^2)/r.radio^2; end
kap = pista.kap; ds = pista.ds; n = numel(kap);
den = m*kap - r.mu_y*qL; vc = P.motor.n_max*pi/30/G*r.radio*ones(n,1);
i = den > 0; vc(i) = min(vc(i), sqrt(r.mu_y*m*g./den(i)));
tabT = M.Tmax; w1 = M.w(1); dw = M.w(2)-M.w(1); nw = numel(M.w); v0 = o.v0;
for vez = 1:(1+3*o.cerrada)
    v = vc; v(1) = min(v0,vc(1));
    for i = 1:n-1
        V = v(i); N = m*g + qL*V^2; Re = qD*V^2 + r.Crr*N;
        e = sqrt(max(0,1-(m*V^2*kap(i)/(r.mu_y*N))^2));
        x = (V/r.radio*G - w1)/dw + 1; j = min(max(floor(x),1),nw-1); x = min(max(x,1),nw);
        Tm = tabT(j) + (tabT(j+1)-tabT(j))*(x-j); Fm = Tm*G*eta/r.radio;
        mu = r.mu_x*e; c = hL*m/mef; Ft = max(0, mu*(N*fd - Re*c)/(1 - mu*c));
        v(i+1) = min(vc(i+1), sqrt(max(0.01, V^2 + 2*(min(Fm,Ft)-Re)/mef*ds)));
    end
    b = v; if o.cerrada, b(n) = min(b(n), vc(1)); end
    for i = n:-1:2
        V = b(i); N = m*g + qL*V^2; e = sqrt(max(0,1-(m*V^2*kap(i)/(r.mu_y*N))^2));
        b(i-1) = min(b(i-1), sqrt(V^2 + 2*(r.mu_x*N*e + qD*V^2 + r.Crr*N)/mef*ds));
    end
    if o.cerrada, listo = abs(b(n)-v0) < 1e-3; v0 = b(n); if listo, break, end, end
end
vm = (b(1:end-1)+b(2:end))/2; dt = ds./vm; ax = diff(b.^2)/(2*ds);
F = mef*ax + qD*vm.^2 + r.Crr*(m*g + qL*vm.^2); Tm = max(0,F)*r.radio/(G*eta); w = vm/r.radio*G;
Tm = min(Tm, interp1(M.w,M.Tmax,min(max(w,w1),M.w(end))));
wq = min(max(w,w1),M.w(end)); Tq = min(Tm,M.Tg(end)); Pb = interp2(M.Tg',M.w,M.PbatL,Tq,wq); Pd = interp2(M.Tg',M.w,M.PdcL,Tq,wq);
q0 = Tm <= 0; vacio = P.elec.P_aux + P.inv.perd_fija + P.motor.perd_lineal*w(q0) + P.motor.perd_cuad*w(q0).^2;   % sin regeneracion: al frenar el Bamocar sigue prendido y el motor gira
Pd(q0) = vacio; Pb(q0) = vacio;
R = struct('t',sum(dt),'E_kWh',sum(Pb.*dt)/3.6e6,'s',pista.s,'v',b,'T',Tm,'w',w,'ax',ax,'ay',vm.^2.*kap(1:end-1), ...
    'Pdc',Pd,'Pbat',Pb,'dt',dt,'mef',mef,'frac_fondo',sum(dt(Tm>=0.98*interp1(M.w,M.Tmax,wq)))/sum(dt));
R.kWh_km = R.E_kWh/(ds*(n-1)/1e3);
Ir = Tm./P.motor.kT_nominal; R.I_rms = sqrt(sum(Ir.^2.*dt)/sum(dt));      % Arms, minimo (sin debilitamiento de campo)
end
