"""Skidpad del E14 calculado aparte de Simulink: cuatro ruedas en regimen, con transferencia de carga, inclinacion, deriva y el Drexler.
Usa el mismo archivo de neumatico, pero evaluado en Python. Sirve para juzgar la corrida de Simulink con algo que si ve el subviraje."""
import sys, os, math, json
import numpy as np
from scipy.optimize import least_squares
B = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(B, '..', 'simulink', 'neumatico')); import revisar_neumatico as N
m, L, h, t, g, r, tras = 318., 1.6, .340, 1.25, 9.80665, .27, .55; b = L*(1-tras); a = L*tras; mu_ = 2*15.      # masa no suspendida por eje, aprox
kw = (8480., 10580.); rc = (.0092, -.2602); Ck = N.c['PKX1']; qL = .5*1.225*1.0
def resuelve(v, R, Tpre=27.5, ramp=.30, cam_tras=50.9, ay_=None):
    ay = v*v/R; K = [k*t*t/2 for k in kw]; W = (m*(1-tras)*g, m*tras*g); ms = [w/g-mu_ for w in W]; hra = rc[0]+(rc[1]-rc[0])*a/L; hs = (m*h-2*mu_*r)/sum(ms)
    phi = sum(ms)*ay*(hs-hra)/(sum(K)-sum(ms)*g*(hs-hra)); dF = [(K[i]*phi+ms[i]*ay*rc[i]+mu_*ay*r)/t for i in (0, 1)]; z = phi*t/2; fi = math.degrees(phi)
    # del-int, del-ext, tras-int, tras-ext. Si la rueda interior de un eje se levanta, lo que falta transferir lo toma el otro eje
    e = [min(dF[i], W[i]/2-5) for i in (0, 1)]; e = [min(W[0]/2-5, e[0]+dF[1]-e[1]), min(W[1]/2-5, e[1]+dF[0]-e[0])]; Fz = [W[0]/2-e[0], W[0]/2+e[0], W[1]/2-e[1], W[1]/2+e[1]]
    def eq(x, todo=False):
        d, be, Fx = x; w = v/R; al = []; u = v*math.cos(be)
        for xw, y, de in ((a, t/2, d), (a, -t/2, d), (-b, t/2, 0), (-b, -t/2, 0)): al.append(math.atan2(v*math.sin(be)+w*xw, u-w*y)-de)
        cast = math.degrees(d)*math.sin(math.radians(5)); ga = [fi+1-20.1*z-cast, fi-1-20.1*z-cast, fi+cam_tras*z, fi+cam_tras*z]     # inclinacion hacia afuera, grados
        dT = Tpre+ramp*abs(Fx)*r/2; Fl = [(Fx/2+dT/r), (Fx/2-dT/r)]; kap = [0, 0]+[f/(Ck*max(q, 50)) for f, q in zip(Fl, Fz[2:])]
        Fy = [(1 if i % 2 == 0 else -1)*N.fy(Fz[i], (1 if i % 2 == 0 else -1)*al[i], (1 if i % 2 == 0 else -1)*math.radians(ga[i]), kap[i]) for i in range(4)]
        Fd = [-.015*q for q in Fz[:2]]; X = sum(Fl)+sum(Fd[i]*math.cos(d)-Fy[i]*math.sin(d) for i in (0, 1))-.015*(Fz[2]+Fz[3])-.5*1.225*CdA*v*v+m*ay*math.sin(be)
        Y = Fy[0]*math.cos(d)+Fy[1]*math.cos(d)+Fy[2]+Fy[3]-m*ay*math.cos(be)
        Mz = a*(Fy[0]+Fy[1])*math.cos(d)-b*(Fy[2]+Fy[3])+t/2*(Fy[0]-Fy[1])*math.sin(d)+t/2*(Fl[1]-Fl[0])-20
        if todo: return dict(ay=ay/g, roll=fi, Fz=Fz, Fy=Fy, al=[math.degrees(q) for q in al], ga=ga, giro=math.degrees(d), Fx=Fx, dT=dT)
        return [X/100, Y/100, Mz/100]
    s = min((least_squares(eq, x0, bounds=([0, -.21, -200], [.6, .2, 1400])) for x0 in ((.2, -.02, 400), (.3, -.05, 700))), key=lambda q: q.cost); return s.cost, eq(s.x, True)
P = open(os.path.join(B, '..', 'esus_params.m'), encoding='utf-8').read(); import re
p = lambda k: float(re.search(r"'%s'\s+([-\d.]+)" % re.escape(k), P)[1]); CdA = p('aero.Cd')*p('aero.area')
def limite(R=9.125, **k):
    """Sube la velocidad de a 0,02 m/s hasta que ya no hay equilibrio (deriva del auto acotada a 12 grados: sin derrape)."""
    v = 8.; o = None
    while v < 14:
        c, q = resuelve(v, R, **k)
        if c > 1e-6: break
        o = q; v += .02
    return v-.02, o
if __name__ == '__main__':
    S = {}
    for n, k in (('como esta', {}), ('diferencial abierto', dict(Tpre=0, ramp=0)), ('sin cambio de camber atras', dict(cam_tras=0))):
        v, o = limite(**k); S[n] = dict(v=v, t=2*math.pi*9.125/v, **o); print('%-28s v %.2f m/s  vuelta %.3f s  ay %.3f g  rolido %.1f  giro %.1f' % (n, v, S[n]['t'], o['ay'], o['roll'], o['giro'])); print('    Fz', np.round(o['Fz']), 'Fy', np.round(o['Fy']), 'deriva', np.round(o['al'], 1), 'inclin', np.round(o['ga'], 1), 'dT %.0f Fx %.0f' % (o['dT'], o['Fx']))
    json.dump(S, open(os.path.join(B, 'skidpad_papel.json'), 'w'), indent=1)
