"""Valores esperados para el banco electrico (prueba 4), con las mismas funciones de calculo.py."""
import os, csv, math
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'calculo.py'), encoding='utf-8').read().split("R_ = {}")[0]
exec(src)
def punto(rpm, Tq):
    w = rpm*pi/30; V = Voc; lim = min(cap, Vmin*(Voc-Vmin)/R, p('bat.I_pico')*(Voc-p('bat.I_pico')*R))
    for _ in range(80):
        T = min(Tq, Tmax(w, V)); q, I = perdidas(T, w, V)
        if T*w+q+aux > lim:
            lo, hi = 0.0, T
            for _ in range(45):
                T = (lo+hi)/2; q, I = perdidas(T, w, V); lo, hi = (T, hi) if T*w+q+aux < lim else (lo, T)
        Vn = barra(T*w+q+aux)
        if abs(Vn-V) < 1e-8: break
        V = Vn
    return T, V, T*w+q+aux, I
if __name__ == '__main__':
    f = os.path.join(AQ, '..', 'simulink', 'resultados', 'p4_banco.csv'); peor = [0, 0, 0]
    print('  rpm  pedido |  T modelo  T papel    dif |  P modelo   P papel   dif % |  V dif   I dif')
    for r in csv.DictReader(open(f)):
        e = punto(float(r['rpm']), float(r['Tpedido'])); T, V, P_, I = (float(r[k]) for k in ('T', 'V', 'P', 'Ifase')); d = (T-e[0], 100*(P_/e[2]-1), V-e[1])
        peor = [max(a, abs(b)) for a, b in zip(peor, d)]
        print(f"{float(r['rpm']):5.0f} {float(r['Tpedido']):6.0f}  | {T:8.3f} {e[0]:8.3f} {d[0]:+7.3f} | {P_:9.1f} {e[2]:9.1f} {d[1]:+7.3f} | {d[2]:+6.3f} {I-e[3]:+6.2f}")
    print('peor: %.3f N.m, %.3f %% de potencia, %.3f V' % tuple(peor))
