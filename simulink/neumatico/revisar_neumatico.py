"""Evalua la Magic Formula 6.2 del .tir por fuera de Simulink, con lo que vio cada rueda (p7_neumatico.csv), y compara la fuerza lateral.
Sirve para saber si el neumatico de Simulink hace lo que dicen sus coeficientes. Tambien separa cuanto agarre quita la inclinacion."""
import re, os, math, json
import numpy as np
A = os.path.dirname(os.path.abspath(__file__)); s = open(os.path.join(A, 'e14_195_550R13.tir'), encoding='utf-8').read()
c = {k: float(v) for k, v in re.findall(r'(?m)^([A-Z_0-9]+)\s*=\s*([-\d][\w.+-]*)\s', s)}; g = lambda k: c.get(k, 0.0)
Fz0 = c['FNOMIN']; sg = np.sign
def fy(Fz, al, ga, kap=0.0):
    """al y ga en rad, convenio ISO de la rueda izquierda. Presion nominal."""
    df = (Fz-Fz0)/Fz0; a = math.tan(al); gs = math.sin(ga)
    Kya = g('PKY1')*Fz0*(1-g('PKY3')*abs(gs))*math.sin(g('PKY4')*math.atan(Fz/Fz0/((g('PKY2')+g('PKY5')*gs*gs))))*g('LKY')
    Kyg = Fz*(g('PKY6')+g('PKY7')*df)*g('LKYC'); Svg = Fz*(g('PVY3')+g('PVY4')*df)*gs*g('LKYC')*g('LMUY')
    Sv = Fz*(g('PVY1')+g('PVY2')*df)*g('LVY')*g('LMUY')+Svg; Sh = (g('PHY1')+g('PHY2')*df)*g('LHY')+(Kyg*gs-Svg)/(Kya)
    ay = a+Sh; mu = (g('PDY1')+g('PDY2')*df)*(1-g('PDY3')*gs*gs)*g('LMUY'); D = mu*Fz; C = g('PCY1')*g('LCY')
    E = min(1, (g('PEY1')+g('PEY2')*df)*(1+g('PEY5')*gs*gs-(g('PEY3')+g('PEY4')*gs)*sg(ay))*g('LEY')); B = Kya/(C*D)
    F = D*math.sin(C*math.atan(B*ay-E*(B*ay-math.atan(B*ay))))+Sv
    Byk = (g('RBY1')+g('RBY4')*gs*gs)*math.cos(math.atan(g('RBY2')*(a-g('RBY3')))); Shk = g('RHY1')+g('RHY2')*df; Cyk = g('RCY1'); Ey = g('REY1')+g('REY2')*df
    G = lambda k: math.cos(Cyk*math.atan(Byk*k-Ey*(Byk*k-math.atan(Byk*k))))
    Dv = mu*Fz*(g('RVY1')+g('RVY2')*df+g('RVY3')*gs)*math.cos(math.atan(g('RVY4')*a)); return F*G(kap+Shk)/G(Shk)+Dv*math.sin(g('RVY5')*math.atan(g('RVY6')*kap))
if __name__ == '__main__':
    X = np.loadtxt(os.path.join(A, '..', 'resultados', 'p7_neumatico.csv'), delimiter=','); mejor = None
    for m in ((1, 1), (1, -1), (-1, 1), (-1, -1)):
        for lado in (1, -1):                                  # la derecha puede estar espejada
            e = [];
            for r in X:
                q = lado if r[1] > 10 else 1; e.append(r[6]-q*fy(r[2], q*m[0]*r[3], q*m[1]*r[4], r[5]))
            e = np.array(e); k = np.sqrt(np.mean(e**2)); print('signos', m, 'espejo', lado, 'error rms %.1f N, max %.1f N' % (k, abs(e).max()))
            if mejor is None or k < mejor[0]: mejor = (k, m, lado, e)
    k, m, lado, e = mejor; print('-> mejor:', m, lado, 'rms %.1f N = %.2f %% de la mayor fuerza' % (k, 100*k/abs(X[:, 6]).max()))
    r = X[np.isclose(X[:, 0], 4.0, atol=.02)]
    for q in r:
        z = lado if q[1] > 10 else 1; f = lambda al, ga: z*fy(q[2], z*m[0]*al, z*m[1]*ga, q[5])
        pk = lambda ga: max(f(al, ga) for al in np.radians(np.linspace(-20, 20, 801))); print('rueda %2d  Fz %5.0f  Fy Simulink %5.0f  Python %5.0f  | maximo posible %5.0f (mu %.2f), sin inclinacion %5.0f (mu %.2f), inclinacion %.1f' % (q[1], q[2], q[6], f(q[3], q[4]), pk(q[4]), pk(q[4])/q[2], pk(0), pk(0)/q[2], math.degrees(q[4])))
