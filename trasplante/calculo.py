"""Matematica del trasplante E14: cortes, numeros y prueba de que la energia cierra. No usa MATLAB.
Lee los datos de ../esus_params.m y escribe resultado.json para el visor.   python calculo.py"""
import re, json, math, os
import numpy as np
AQ = os.path.dirname(os.path.abspath(__file__)); pi = math.pi; g = 9.81
txt = open(os.path.join(AQ, '..', 'esus_params.m'), encoding='utf-8').read()
P = {m[1]: float(m[2]) for m in re.finditer(r"^'([\w.]+)'\s+(-?[\d.eE+-]+)\s", txt, re.M)}
p = P.__getitem__
# ---------- motor + Bamocar: torque maximo y perdidas con el voltaje EN BORNES como dato
pp = p('motor.pares'); r2 = math.sqrt(2); Vm_ = lambda V: p('inv.modulacion')*V/math.sqrt(3)
psi = p('motor.Ke')*r2/math.sqrt(3)/(pi/30*pp); Rs = p('motor.Rs')*(1+0.00393*(p('motor.T_bobinado')-25))
k0 = p('motor.kT_nominal'); sat = max(0, (k0*p('motor.I_pico')-p('motor.T_pico'))/p('motor.I_pico')**2)
def Lkv(I, kv):
    we = pp*kv*370*pi/30; iq = I*r2; return math.sqrt(Vm_(370)**2-(we*psi+p('motor.Rs')*iq)**2)/(we*iq)
L = (Lkv(p('motor.I_continua'), p('motor.KV_nominal'))+Lkv(p('motor.I_pico'), p('motor.KV_pico')))/2
Imax = min(p('inv.I_pico'), p('motor.I_pico')*r2)
ID = -np.linspace(0, Imax, 1601)
def torque(id_, iq): I = np.hypot(id_, iq)/r2; return (k0-sat*I)*iq/r2
def iq_volt(id_, w, V):                      # iq maximo que permite el voltaje
    we = pp*w; a = Rs**2+(we*L)**2; b = 2*Rs*we*psi; c = (Rs*id_)**2+(we*(L*id_+psi))**2-Vm_(V)**2
    d = b*b-4*a*c; return np.where(d >= 0, (-b+np.sqrt(np.maximum(d, 0)))/(2*a), -1.0)
def Tmax(w, V):
    iq = np.minimum(np.sqrt(np.maximum(Imax**2-ID**2, 0)), iq_volt(ID, w, V)); return float(np.max(np.where(iq > 0, torque(ID, iq), 0)))
def perdidas(T, w, V):                       # minima corriente que da T a ese voltaje
    base = p('motor.perd_lineal')*w+p('motor.perd_cuad')*w*w+p('inv.perd_fija')
    iq = np.full_like(ID, T*r2/k0)
    for _ in range(12): iq = T*r2/(k0-sat*np.hypot(ID, iq)/r2)
    ok = (iq <= iq_volt(ID, w, V)+1e-9) & (np.hypot(ID, iq) <= Imax*1.0005)
    I = (np.hypot(ID, iq)/r2)[ok]; I = I.min() if I.size else Imax/r2
    return base+3*Rs*I*I+p('inv.perd_lineal')*I, I
# ---------- corte electrico: barra sin convertidor
Voc = p('bat.serie')*p('bat.V_nominal'); R = p('bat.R_pack'); Vmin = p('bat.serie')*p('bat.V_min'); cap = min(p('regla.P_max'), p('ctrl.P_tope')); aux = p('elec.P_aux')
barra = lambda Pd: (Voc+math.sqrt(max(Voc**2-4*R*Pd, 0)))/2
def operar(w, pedal=1.0):                    # resuelve motor y barra juntos
    V = Voc
    for n in range(60):
        T = Tmax(w, V)*pedal; q, I = perdidas(T, w, V); Pd = T*w+q+aux
        lim = min(cap, Vmin*(Voc-Vmin)/R, 420*(Voc-420*R))
        if Pd > lim:
            lo, hi = 0.0, T
            for _ in range(40):
                T = (lo+hi)/2; q, I = perdidas(T, w, V); Pd = T*w+q+aux; lo, hi = (T, hi) if Pd < lim else (lo, T)
        Vn = barra(Pd)
        if abs(Vn-V) < 1e-7: return T, q, I, Pd, Vn, n+1
        V = Vn
    return T, q, I, Pd, V, 99
R_ = {}
# ---------- 1. corte mecanico
G = p('trans.relacion'); et = p('trans.eficiencia'); rr = p('rueda.radio'); Jm = p('motor.inercia'); Jw = p('rueda.inercia')
ks = 80e9*pi*0.025**4/32/0.45                # semieje 4140 de 25 mm (planilla), largo supuesto 0,45 m
R_['mec'] = dict(JG2=Jm*G*G, por_rueda=Jm*G*G/2, error_modo_giro=100*(Jm*G*G/2)/Jw, k_semieje=ks, f_rotor=math.sqrt(2*ks/(Jm*G*G))/2/pi,
                 masa_rotor=Jm*G*G/rr**2, masa_ruedas=4*Jw/rr**2, T_eje_max=G*et*Tmax(1, Voc), T_eje_44=4.4*et*Tmax(1, Voc))
# ---------- 2. corte electrico
Pn = 70e3; Vn = barra(Pn); C = 320e-6; rneg = Vn**2/Pn
R_['dc'] = dict(Pmax_teorica=Voc**2/4/R, P_por_Vmin=Vmin*(Voc-Vmin)/R, margen=rneg/R, tau_us=1e6*C*R/(1-R/rneg), E_cond=0.5*C*Voc**2, L_max_uH=1e6*R*C*rneg)
w5 = 5000*pi/30; T650 = Tmax(w5, 650); To = operar(w5)
R_['dcdc'] = dict(T_650=T650, P_650=T650*w5/1e3, T_real=To[0], P_real=To[0]*w5/1e3, V_real=To[4], exceso=100*(T650/To[0]-1))
# ---------- 3. tablas: cuanta resolucion hace falta
rng = np.random.default_rng(1)
def error_tabla(nw, nv, nT):
    W = np.linspace(50, 6500, nw)*pi/30; Vv = np.linspace(290, 425, nv); Tv = np.linspace(0, 1, nT)
    TM = np.array([[Tmax(w, V) for V in Vv] for w in W]); e = []; 
    for w, V in zip(rng.uniform(W[0], W[-1], 250), rng.uniform(290, 425, 250)):
        i = min(np.searchsorted(W, w)-1, nw-2); j = min(np.searchsorted(Vv, V)-1, nv-2); a = (w-W[i])/(W[i+1]-W[i]); b = (V-Vv[j])/(Vv[j+1]-Vv[j])
        e.append(abs((1-a)*(1-b)*TM[i, j]+a*(1-b)*TM[i+1, j]+(1-a)*b*TM[i, j+1]+a*b*TM[i+1, j+1]-Tmax(w, V)))
    return float(max(e))
R_['tabla'] = [dict(nw=n, nv=v, err=error_tabla(n, v, 2)) for n, v in ((14, 3), (66, 6), (131, 10))]
# ---------- 4. auto: lo que la planilla permite despejar
m, b_, h, t_ = p('auto.masa'), p('auto.batalla'), p('auto.h_cg'), p('auto.trocha'); kw = (12200., 12100.); f = (2.3, 2.1); MR = (0.52, 0.48); z = ((.52, .68), (.50, .70))
ms = [k/(2*pi*q)**2 for k, q in zip(kw, f)]; eje = (m*(1-p('auto.frac_trasera')), m*p('auto.frac_trasera')); mu_ = [(e-2*s)/2 for e, s in zip(eje, ms)]
S = 2*sum(ms); U = m-S
R_['auto'] = dict(ms=ms, mu=mu_, suspendida=S, no_suspendida=U, K=[k/q**2 for k, q in zip(kw, MR)], pre_mm=[1e3*s*g/q/(k/q**2) for s, q, k in zip(ms, MR, kw)],
   roll=[k*t_**2/2*pi/180 for k in kw], c=[[2*zz*math.sqrt(k*s)/q**2 for zz in zs] for k, s, q, zs in zip(kw, ms, MR, z)],
   h_susp=(m*h-U*rr)/S, x_cg=b_*2*ms[1]/S, hundido_mm=[1e3*s*g/k for s, k in zip(ms, kw)], Fz=[e*g/2 for e in eje],
   lift80=0.5*p('aero.rho')*-p('aero.Cl_abajo')*p('aero.area')*(80/3.6)**2, drag80=0.5*p('aero.rho')*p('aero.Cd')*p('aero.area')*(80/3.6)**2)
Fz = m*g/4; df = (Fz-6000)/6000
R_['neum'] = dict(Fz=Fz, mux=1.0422-0.0827*df, muy=0.8784-0.06445*df, LMUX=p('rueda.mu_x')/(1.0422-0.0827*df), LMUY=p('rueda.mu_y')/(0.8784-0.06445*df))
# ---------- 5. recta de 75 m con el motor y la barra resueltos juntos, contra MATLAB
mef = m+(4*Jw+Jm*G*G)/rr**2; qd = 0.5*p('aero.rho')*p('aero.area'); 
vt = np.linspace(0, 34, 341); OP = [operar(max(v/rr*G, 5*pi/3)) for v in vt]; Tt = np.array([o[0] for o in OP]); Pt = np.array([o[3] for o in OP])
def acc(v): N = m*g+qd*p('aero.Cl_abajo')*v*v; return (np.interp(v, vt, Tt)*G*et/rr-qd*p('aero.Cd')*v*v-p('rueda.Crr')*N)/mef
def recta(dt):
    v = x = t = 0.0
    while True:
        a1 = acc(v); a2 = acc(v+dt/2*a1); a3 = acc(v+dt/2*a2); a4 = acc(v+dt*a3); vn = v+dt/6*(a1+2*a2+2*a3+a4); xn = x+dt*(v+vn)/2+dt*dt/12*(acc(v)-acc(vn))
        if xn >= 75: return t+dt*(75-x)/(xn-x), v
        v, x, t = vn, xn, t+dt
t75, v75 = recta(1e-3); R_['recta'] = dict(t75=t75, v75=v75*3.6, matlab=5.387, dif=100*(t75/5.387-1), iteraciones=max(o[5] for o in OP))
# ---------- 6. sistema completo: rotor, diferencial, semiejes flexibles, ruedas, auto. Auditoria de energia
def sistema(dt, T_pre=10.0, giro=0.5, tfin=4.0, potencia_en_tabla=False):
    cs = 0.02*2*math.sqrt(ks*Jw); Ck = 15.0; FzR = eje[1]*g/2; eps = 0.05
    Vg = np.linspace(0, 40, 161); OPg = [operar(max(v/rr*G, 5*pi/3)) for v in Vg]; tab = [np.array([o[k] for o in OPg]) for k in (0, 1, 3)]
    nom = ['calor motor e inversor', 'auxiliares', 'calor del pack', 'cadena', 'embrague Drexler', 'amortiguacion semiejes', 'deslizamiento', 'aire', 'rodadura', 'trabajo de giro']
    def f(s, t):
        v, wm, wl, wr, al, ar = s[:6]; vv = abs(wm)*rr/G
        Tm, q, Pt_ = (float(np.interp(vv, Vg, y)) for y in tab); Pd = Pt_ if potencia_en_tabla else Tm*wm+q+aux; Vd = barra(Pd); Ib = Pd/Vd
        yaw = giro*math.sin(2*pi*0.5*t); vl, vr = v-yaw*t_/2, v+yaw*t_/2; wd = wm/G; dw = wl-wr; A = ks*(al-ar)
        d = dw
        for _ in range(30):                       # reparto del diferencial: sale de un balance, no se impone
            F = A+cs*(d-dw)+2*T_pre*math.tanh(d/eps); dF = cs+2*T_pre/eps/math.cosh(min(abs(d/eps), 50))**2; st = F/dF; d -= max(-0.05, min(0.05, st))
            if abs(st) < 1e-13: break
        wa, wb = wd+d/2, wd-d/2; Ta, Tb = ks*al+cs*(wa-wl), ks*ar+cs*(wb-wr); Tc = Ta+Tb; Tin = Tc/(G*et) if Tc > 0 else Tc*et/G
        Fl = FzR*1.5*math.tanh(Ck*(wl*rr-vl)/max(v, 1)/1.5); Fr = FzR*1.5*math.tanh(Ck*(wr*rr-vr)/max(v, 1)/1.5)
        D = qd*p('aero.Cd')*v*v; Rr = p('rueda.Crr')*m*g
        ds = [(Fl+Fr-D-Rr)/(m+2*Jw/rr**2), (Tm-Tin)/Jm, (Ta-Fl*rr)/Jw, (Tb-Fr*rr)/Jw, wa-wl, wb-wr]
        Pper = [q, aux, R*Ib*Ib, Tin*wm-Tc*wd, Tc*wd-Ta*wa-Tb*wb, cs*((wa-wl)**2+(wb-wr)**2), Fl*(wl*rr-vl)+Fr*(wr*rr-vr), D*v, Rr*v, Fl*vl+Fr*vr-(Fl+Fr)*v]
        return np.array(ds+[Voc*Ib]+Pper), (Ta, Tb, d)
    v0 = 8.0; s = np.zeros(17); s[:6] = [v0, v0/rr*G, v0/rr, v0/rr, 0, 0]
    KE = lambda s: 0.5*(m+2*Jw/rr**2)*s[0]**2+0.5*Jm*s[1]**2+0.5*Jw*(s[2]**2+s[3]**2)+0.5*ks*(s[4]**2+s[5]**2)
    e0 = KE(s); dm = 0; n = round(tfin/dt)
    for i in range(n):
        t = i*dt; k1, o = f(s, t); k2, _ = f(s+dt/2*k1, t+dt/2); k3, _ = f(s+dt/2*k2, t+dt/2); k4, _ = f(s+dt*k3, t+dt); s = s+dt/6*(k1+2*k2+2*k3+k4); dm = max(dm, abs(o[0]-o[1]))
    Ein = s[6]; per = s[7:]; dK = KE(s)-e0
    return dict(dt_ms=dt*1e3, entra_kJ=Ein/1e3, cinetica_kJ=dK/1e3, perdidas_kJ={k: float(x)/1e3 for k, x in zip(nom, per)}, residuo_ppm=1e6*(Ein-dK-per.sum())/Ein, dif_semiejes=dm, v_fin=s[0]*3.6)
A1, A2 = sistema(4e-4), sistema(2e-4); R_['residuo_potencia_en_tabla_ppm'] = sistema(4e-4, potencia_en_tabla=True)['residuo_ppm']; R_['energia'] = A2; R_['energia_grueso'] = dict(dt_ms=A1['dt_ms'], residuo_ppm=A1['residuo_ppm'], v_fin=A1['v_fin'])
vv = 80/3.6; R_['libre'] = dict(rod=p('rueda.Crr')*(m*g-R_['auto']['lift80']), mef=mef); R_['libre']['decel'] = (R_['auto']['drag80']+R_['libre']['rod'])/mef; R_['giro_Nm'] = R_['mec']['por_rueda']*(0.5*pi)*t_/2/rr; R_['L_uH'] = L*1e6; R_['T0'] = Tmax(1, Voc)
json.dump(R_, open(os.path.join(AQ, 'resultado.json'), 'w', encoding='utf-8'), indent=1, ensure_ascii=False)
if __name__ == '__main__': print(json.dumps(R_, indent=1, ensure_ascii=False, default=float))
