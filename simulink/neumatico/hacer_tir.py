"""Genera el neumatico equivalente del E14 a partir del generico de la plantilla (solo cambia las lineas de la lista)."""
import re, os
A = os.path.dirname(os.path.abspath(__file__))
s = open(os.path.join(A, '..', 'trabajo/Libraries/Vehicle/Tire/Data_TIR/fsae190_50R10.tir'), encoding='utf-8', errors='replace').read()
c = {'UNLOADED_RADIUS': 0.275, 'MASS': 9.0, 'IXX': 0.22, 'IYY': 0.35, 'RIM_RADIUS': 0.1651, 'WIDTH': 0.195, 'RIM_WIDTH': 0.1778, 'ASPECT_RATIO': 0.55,
     'VERTICAL_STIFFNESS': 156000, 'LMUX': 1.3463, 'LMUY': 1.6052, 'QSY1': 0.015, 'QSY3': 0, 'QSY4': 0, 'QSY7': 1,
     'Q_FZ2': 0,          # rigidez vertical lineal. Con el 19,2 de la plantilla la raiz de abajo sale negativa y Simulink entrega fuerza cero sin avisar
     'DREFF': 0.1225}     # radio de rodadura 0,270 m con 780 N por rueda (esus_params)
for k, v in c.items():
    s, n = re.subn(r'(?m)^(%s\s*=\s*)[-\d][\w.+-]*' % k, lambda m: m[1]+str(v), s); assert n == 1, (k, n)
n = lambda k: float(re.search(r'(?m)^%s\s*=\s*([-\d][\w.+-]*)' % k, s)[1])
raiz = (n('VERTICAL_STIFFNESS')*n('UNLOADED_RADIUS')/n('FNOMIN'))**2-4*n('Q_FZ2'); assert raiz > 0, 'El neumatico no haria fuerza: rigidez, radio y Q_FZ2 no son compatibles'
a = '! This is an example .tir file using generic magic formula'; assert a in s
s = s.replace(a, '! E14: 195/550R13 EQUIVALENTE. NO ES UN ENSAYO DE DUNLOP.\n! Curvas genericas de la plantilla con radio, masa, inercia, rodadura 0.015 y agarre maximo 1.5 supuestos.\n! Texto original: generic magic formula', 1)
open(os.path.join(A, 'e14_195_550R13.tir'), 'w', encoding='utf-8', newline='\n').write(s)
