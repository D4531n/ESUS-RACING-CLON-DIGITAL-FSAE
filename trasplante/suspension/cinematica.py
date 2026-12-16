"""Puntos reales de la suspension del E14 (rotulas del CAD) y su cinematica, contra la planilla de diseno.
Sistema del auto: x adelante, y izquierda, z arriba, origen en el suelo bajo el eje delantero. Unidades: mm."""
import json, os
import numpy as np
from scipy.optimize import fsolve
A = os.path.dirname(os.path.abspath(__file__)); P = json.load(open(A+'/piezas.json', encoding='utf-8'))
Y0, H0, B = 708.9, 297.5, 1600.0   # eje delantero en el CAD, altura del origen del modulo sobre el suelo, batalla
def rot(txt, y=None):              # centro de la bola de una rotula, lado X > 0
    c = [o for o in P if txt in o['pieza'] and 'Componente2' in o['pieza'] and o['esferas'] and o['cm'][0] > 0]; assert len(c) == 1, (txt, len(c)); return c[0]['esferas'][0][0]
def ball(n): 
    c = [o for o in P if n in o['pieza'] and 'M8 ball' in o['pieza'] and o['cm'][0] > 0]; return sorted([o['esferas'][0][0] for o in c])   # [chasis, balancin]
def eje(txt): 
    c = [np.array(o['cm']) for o in P if txt in o['pieza'] and '61900' in o['pieza'] and o['solido'] == 0 and o['cm'][0] > 0]; assert len(c) == 2; return c[0], c[1]
J = 'THREAD) v3(Simetría):%d/'; T = lambda p: np.array([-(p[1]-Y0), p[0], p[2]+H0])
sh = {1: ball('v8(Simetría):2/'), 2: ball('v8(Simetría):1/')}; bc = {1: eje('Balancin delantero 3 v55(Simetría)'), 2: eje('Balancin trasero 3 v46(Simetría)')}
H = {}
for e, q in {1: dict(LiF=14, LiR=13, Lo=9, UiF=12, UiR=11, Uo=10, Pa=16, Pb=3), 2: dict(LiF=7, LiR=8, Lo=6, UiF=4, UiR=5, Uo=1, Pa=15, Pb=2)}.items():
    H[e] = {k: T(rot(J % v)) for k, v in q.items()}
    a, b = T(bc[e][0]), T(bc[e][1]); u = (b-a)/np.linalg.norm(b-a); H[e].update(Sc=T(sh[e][0]), Sb=T(sh[e][1]), Bu=u, Bp=a+u*np.dot(H[e]['Pb']-a, u))
    H[e]['W'] = np.array([0 if e == 1 else -B, 625.0, 270.0])
def gira(p, a, u, t): p = p-a; return a+p*np.cos(t)+np.cross(u, p)*np.sin(t)+u*np.dot(u, p)*(1-np.cos(t))
def postura(h, t):                 # t: giro del brazo inferior; devuelve rueda, camber y largo del amortiguador. La direccion queda fija por un tirante en el plano de la bandeja superior
    uL = h['LiR']-h['LiF']; uL = uL/np.linalg.norm(uL); uU = h['UiR']-h['UiF']; uU = uU/np.linalg.norm(uU); L = np.linalg.norm
    lo = gira(h['Lo'], h['LiF'], uL, t); uo = lambda a: gira(h['Uo'], h['UiF'], uU, a)
    a = fsolve(lambda a: L(uo(a[0])-lo)-L(h['Uo']-h['Lo']), t, xtol=1e-12)[0]; U = uo(a)
    ti, to = h['Ti'], h['To']; k0 = (h['Uo']-h['Lo'])/L(h['Uo']-h['Lo']); k1 = (U-lo)/L(U-lo)
    v = np.cross(k0, k1); c = np.dot(k0, k1); K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]]); R0 = np.eye(3)+K+K@K/(1+c)
    R = lambda s: (lambda Kk: (np.eye(3)+np.sin(s)*Kk+(1-np.cos(s))*Kk@Kk)@R0)(np.array([[0, -k1[2], k1[1]], [k1[2], 0, -k1[0]], [-k1[1], k1[0], 0]]))
    s = fsolve(lambda s: L(lo+R(s[0])@(to-h['Lo'])-ti)-L(to-ti), 0, xtol=1e-12)[0]; M = R(s)
    W = lo+M@(h['W']-h['Lo']); ax = M@np.array([0, 1.0, 0]); pa = gira(h['Pa'], h['UiF'], uU, a)
    b = fsolve(lambda b: L(gira(h['Pb'], h['Bp'], h['Bu'], b[0])-pa)-L(h['Pb']-h['Pa']), 0, xtol=1e-12)[0]; sb = gira(h['Sb'], h['Bp'], h['Bu'], b)
    return W, np.degrees(np.arcsin(ax[2])), np.degrees(np.arctan2(-ax[0], ax[1])), L(sb-h['Sc']), b, lo, U
def corte(p, q, r, s):             # corte de dos rectas 2D (p,q) y (r,s)
    d = np.array([q-p, r-s]).T; k = np.linalg.solve(d, r-p); return p+k[0]*(q-p)
def plano_yz(i1, i2, x): w = (x-i1[0])/(i2[0]-i1[0]); return (i1+w*(i2-i1))[1:]
out = {}; print('%-34s %10s %10s   %10s %10s' % ('', 'delantero', 'planilla', 'trasero', 'planilla')); R = {}
for e in (1, 2):
    h = H[e]
    # tirante: no viene en el CAD. Adelante sale de la cremallera con el brazo de 83 mm de la planilla. Atras parte del pivote trasero de la bandeja inferior y va en su plano,
    # asi no gira la rueda al comprimir. El bloque de la plantilla lo amarra a esa bandeja.
    if e == 1: h['To'] = h['Lo']+np.array([83.0, -8.0, 4.0]); iL = h['LiF']; 
    else:
        N = np.cross(h['LiR']-h['LiF'], h['Lo']-h['LiF']); h['To'] = h['Lo']+np.array([-70.0, 0, 70.0*N[0]/N[2]]); iL = h['LiR']
    xo = h['W'][0]      # centro instantaneo en el plano del eje: de ahi sale la recta del tirante
    pl = lambda a, b, c: (np.cross(b-a, c-a), a)
    def recta(a, b, c, x):         # traza del plano (a,b,c) en x=cte: z = m*y+n
        N, o = pl(a, b, c); m = -N[1]/N[2]; return m, o[2]+(-N[0]*(x-o[0])+N[1]*o[1])/N[2]
    mL, nL = recta(h['LiF'], h['LiR'], h['Lo'], xo); mU, nU = recta(h['UiF'], h['UiR'], h['Uo'], xo); yi = (nU-nL)/(mL-mU); zi = mL*yi+nL
    rc = zi/(yi-625.0)*(-625.0)
    xt = h['To'][0]; mLt, nLt = recta(h['LiF'], h['LiR'], h['Lo'], xt); mUt, nUt = recta(h['UiF'], h['UiR'], h['Uo'], xt); yt = (nUt-nLt)/(mLt-mUt); zt = mLt*yt+nLt
    yin = iL[1]-8 if e == 1 else iL[1]; h['Ti'] = np.array([xt, yin, h['To'][2]+(zt-h['To'][2])*(yin-h['To'][1])/(yt-h['To'][1])])
    if e == 2: h['Ti'] = h['LiR'].copy()
    p0 = postura(h, 0); th = np.linspace(-.17, .17, 41); S = [postura(h, t) for t in th]; z = np.array([s[0][2]-p0[0][2] for s in S]); cam = np.array([s[1]-p0[1] for s in S]); toe = np.array([s[2]-p0[2] for s in S]); sl = np.array([p0[3]-s[3] for s in S])
    o = np.argsort(z); z, cam, toe, sl = z[o], cam[o], toe[o], sl[o]; d = lambda y, x=0: np.interp(x+1, z, y)/2-np.interp(x-1, z, y)/2
    k = h['Uo']-h['Lo']; suelo = h['Lo']-k*h['Lo'][2]/k[2]
    R[e] = dict(rc=rc, ic=[yi, zi], mr=[d(sl, x) for x in (-25, 0, 25)], camber=-d(cam)*1000, toe=d(toe)*1000, caster=np.degrees(np.arctan2(-k[0], k[2])), kpi=np.degrees(np.arctan2(-k[1], k[2])), scrub=625-suelo[1], trail=suelo[0]-h['W'][0], z=z, sl=sl, cam=cam, Ls=p0[3])
    # anti: pendiente de la recta contacto/centro de rueda -> centro instantaneo lateral
    yw = 625.0; pL = lambda x: (lambda m, n: m*yw+n)(*recta(h['LiF'], h['LiR'], h['Lo'], x)); pU = lambda x: (lambda m, n: m*yw+n)(*recta(h['UiF'], h['UiR'], h['Uo'], x))
    a1 = (pL(xo+100)-pL(xo-100))/200; a2 = (pU(xo+100)-pU(xo-100))/200; dx = (pU(xo)-pL(xo))/(a1-a2) if abs(a1-a2) > 1e-9 else np.inf; zz = pL(xo)+a1*dx; R[e]['svic'] = [dx, zz]
f = lambda n, a, pa, b, pb: print('%-34s %10s %10s   %10s %10s' % (n, a, pa, b, pb)); r1, r2 = R[1], R[2]
f('Avance [deg]', '%.2f' % r1['caster'], '5', '%.2f' % r2['caster'], '-'); f('Inclinacion del pivote [deg]', '%.2f' % r1['kpi'], '9', '%.2f' % r2['kpi'], '-')
f('Radio de arrastre [mm]', '%.1f' % r1['scrub'], '37,5', '%.1f' % r2['scrub'], '-'); f('Avance en el suelo [mm]', '%.1f' % r1['trail'], '0', '%.1f' % r2['trail'], '-')
f('Centro de balanceo [mm]', '%.1f' % r1['rc'], '-0,9', '%.1f' % r2['rc'], '-256,6'); f('Cambio de camber [deg/m]', '%.1f' % r1['camber'], '-15', '%.1f' % r2['camber'], '-51,2')
f('Relacion resorte/rueda', '%.3f' % r1['mr'][1], '0,52', '%.3f' % r2['mr'][1], '0,48'); f('  a -25 / +25 mm', '%.3f/%.3f' % (r1['mr'][0], r1['mr'][2]), 'baja poco', '%.3f/%.3f' % (r2['mr'][0], r2['mr'][2]), 'baja')
f('Rigidez en la rueda [N/mm]', '%.2f' % (43.78*r1['mr'][1]**2), '12,2', '%.2f' % (52.54*r2['mr'][1]**2), '12,1'); f('Giro de rueda al comprimir [deg/m]', '%.2f' % r1['toe'], '-', '%.2f' % r2['toe'], '-')
f('Largo amortiguador [mm]', '%.1f' % r1['Ls'], '-', '%.1f' % r2['Ls'], '-')
json.dump({str(e): {k: (np.round(v/(1000 if k != 'Bu' else 1), 6)).tolist() for k, v in H[e].items()} for e in H} | {'resultado': {str(e): {k: (np.round(v, 5).tolist() if isinstance(v, (list, np.ndarray)) else round(float(v), 5)) for k, v in R[e].items()} for e in R}}, open(A+'/puntos_e14.json', 'w', encoding='utf-8', newline='\n'), ensure_ascii=False, indent=1)
for e in H: print(e, {k: np.round(v, 1).tolist() for k, v in H[e].items()})
