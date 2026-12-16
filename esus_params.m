function [P, T] = esus_params(varargin)
%ESUS_PARAMS  Archivo unico de datos del E14. Los tres niveles del clon leen de aqui.
%   P = esus_params            estructura con valores en SI (P.auto.masa, P.motor.Rs, ...)
%   [P,T] = esus_params        ademas, la tabla con unidad, rango, estado y fuente
%   P = esus_params('trans.relacion',4.5,'auto.masa',310)   cambia valores solo para esa corrida
%
%   Para corregir un dato del auto: cambiar SOLO la fila de aqui. Nunca repetir un numero en otro archivo.
%   Estado:  medido     = medido en el auto o en la pieza real
%            hoja       = hoja de datos del fabricante
%            cad        = sale del CAD o del CFD
%            regla      = reglamento
%            declarado  = lo dice la planilla de diseno, falta comprobarlo en el auto
%            supuesto   = nadie lo ha medido; mirar el rango antes de sacar conclusiones

F = {
% nombre                 valor       unidad     bajo      alto     estado       fuente
'auto.masa'              318         'kg'       300       330      'declarado'  'Planilla: 250 kg sin piloto + 68 kg. OptimumLap usaba 330; Simscape 300'
'auto.frac_trasera'      0.55        '-'        0.50      0.58     'declarado'  'Planilla: 45 % adelante con piloto de 68 kg'
'auto.batalla'           1.600       'm'        1.600     1.600    'cad'        'Planilla y CAD'
'auto.trocha'            1.250       'm'        1.250     1.250    'cad'        'Planilla, igual adelante y atras'
'auto.h_cg'              0.340       'm'        0.28      0.36     'cad'        'Planilla, confirmado por Fusion 360; no pesado'
'aero.Cd'                0.814       '-'        0.80      1.10     'cad'        'CFD auto completo mayo 2026, sin el fuselaje nuevo'
'aero.Cl_abajo'         -0.171       '-'       -0.20      0.60     'cad'        'Mismo CFD; negativo = sustentacion (38 N hacia arriba a 80 km/h)'
'aero.area'              0.779       'm2'       0.75      1.20     'cad'        'Area de referencia del mismo CFD'
'aero.rho'               1.162       'kg/m3'    1.11      1.225    'supuesto'   'La misma del CFD. En Piracicaba (550 m, 25 C) serian 1,11'
'rueda.radio'            0.270       'm'        0.262     0.275    'supuesto'   'Dunlop 195/550R13: 0,275 sin carga. Rodadura efectiva no medida'
'rueda.mu_x'             1.5         '-'        1.2       1.7      'supuesto'   'Valor del proyecto OptimumLap, sin ensayo de neumatico'
'rueda.mu_y'             1.5         '-'        1.2       1.7      'supuesto'   'Valor del proyecto OptimumLap, sin ensayo de neumatico'
'rueda.Crr'              0.015       '-'        0.012     0.025    'supuesto'   'Valor del proyecto OptimumLap'
'rueda.inercia'          0.35        'kg*m2'    0.20      0.50     'supuesto'   'Por rueda (neumatico + aro + masa + disco). Sacar del CAD'
'trans.relacion'         3.2         '-'        3.0       5.0      'declarado'  'Planilla. OptimumLap usaba 3,5 y Simscape 8,0. CONTAR DIENTES'
'trans.eficiencia'       0.90        '-'        0.88      0.95     'supuesto'   'Cadena 520 + diferencial + homocineticas'
'trans.precarga'         27.5        'Nm'       25        35       'hoja'       'Manual Drexler Formula Student, p. 13: 30-35 nuevo, 25-30 asentado. Ajustable de 0 a 75'
'trans.bloqueo_acel'     0.60        '-'        0.51      0.88     'hoja'       'Manual Drexler, p. 14: rampa 40 grados, posicion de fabrica. Mismo numero de parte de la cotizacion (DSD-100-100-00712)'
'trans.bloqueo_fren'     0.42        '-'        0.29      0.51     'hoja'       'Manual Drexler, p. 14: rampa 50 grados, posicion de fabrica'
'trans.semieje_d'        0.025       'm'        0.025     0.025    'declarado'  'Planilla: acero 4140 de 25 mm'
'trans.semieje_L'        0.45        'm'        0.35      0.55     'supuesto'   'Falta medirlo'
'susp.k_del'             43780       'N/m'      43780     43780    'hoja'       'Hyperco 250 lb/in, cotizacion Kaz D-379. El eje se deduce de la planilla'
'susp.k_tra'             52540       'N/m'      52540     52540    'hoja'       'Hyperco 300 lb/in, cotizacion Kaz D-379. El eje se deduce de la planilla'
'susp.zeta_comp_del'     0.52        '-'        0.4       0.7      'declarado'  'Planilla, fraccion del amortiguamiento critico'
'susp.zeta_comp_tra'     0.50        '-'        0.4       0.7      'declarado'  'Planilla'
'susp.zeta_ext_del'      0.68        '-'        0.5       0.9      'declarado'  'Planilla'
'susp.zeta_ext_tra'      0.70        '-'        0.5       0.9      'declarado'  'Planilla'
'susp.sube_del'          0.0501      'm'        0.04      0.06     'declarado'  'Planilla: recorrido de la rueda al comprimir'
'susp.baja_del'          0.0581      'm'        0.02      0.06     'declarado'  'Planilla: recorrido de la rueda al extender'
'susp.sube_tra'          0.0474      'm'        0.04      0.06     'declarado'  'Planilla'
'susp.baja_tra'          0.0712      'm'        0.02      0.08     'declarado'  'Planilla'
'susp.camber_del'        -1          'deg'      -3        0        'declarado'  'Planilla, camber estatico'
'susp.camber_tra'        0           'deg'      -3        0        'declarado'  'Planilla, camber estatico'
'dir.factor_c'           0.11963     'm/vuelta' 0.08      0.12     'declarado'  'Planilla: avance de la cremallera por vuelta de volante'
'dir.brazo'              0.083       'm'        0.083     0.083    'declarado'  'Planilla: largo del brazo de direccion'
'freno.mu'               0.45        '-'        0.35      0.55     'supuesto'   'Wilwood no publica el numero. Con 0,45 las presiones de la planilla frenan a 0,97 g, como declara'
'freno.r_disco'          0.114       'm'        0.110     0.118    'supuesto'   'Disco Wilwood de 10,5 pulgadas menos media pastilla'
'freno.d_piston'         0.03175     'm'        0.03175   0.03175  'declarado'  'Planilla: pistones de 1,25 pulgadas, 4 adelante y 2 atras'
'freno.p_max'            45          'bar'      30        70       'supuesto'   'Presion con el pedal a fondo; la planilla da 16,7 y 17,0 bar a 1 g'
'motor.pares'            10          '-'        10        10       'hoja'       'EMRAX 228 v1.7'
'motor.kT_nominal'       0.64        'Nm/Arms'  0.53      0.64     'hoja'       'EMRAX 228 MV v1.7. CAN_config usa 0,53 (87 % de 0,61, Darmstadt; fuente no encontrada)'
'motor.T_pico'           220         'Nm'       191       220      'hoja'       'EMRAX 228 MV v1.7, con 360 Arms durante 30 s'
'motor.I_pico'           360         'Arms'     340       360      'hoja'       'EMRAX 228 MV v1.7 (el manual 5.4 de 2020 decia 340)'
'motor.I_continua'       180         'Arms'     180       180      'hoja'       'EMRAX 228 MV v1.7'
'motor.Rs'               6.95e-3     'ohm'      6.9e-3    7.1e-3   'hoja'       'Por fase a 25 C, v1.7'
'motor.T_bobinado'       80          'C'        40        100      'supuesto'   'Temperatura usada para corregir la resistencia'
'motor.Ke'               0.04474     'Vrms/rpm' 0.0435    0.0460   'hoja'       'Entre fases, v1.7'
'motor.KV_nominal'       12.05       'rpm/Vdc'  12.05     12.05    'hoja'       'v1.7, a corriente continua'
'motor.KV_pico'          8.68        'rpm/Vdc'  8.68      8.68     'hoja'       'v1.7, a corriente pico'
'motor.L_hoja'           76.2e-6     'H'        75.1e-6   77.3e-6  'hoja'       'Promedio Ld/Lq v1.7. No explica los KV; ver esus_motor.m'
'motor.inercia'          0.0393      'kg*m2'    0.0393    0.0398   'hoja'       'Version CC, v1.7'
'motor.n_max'            6500        'rpm'      6500      6500     'hoja'       'v1.7'
'motor.perd_lineal'      1.2         'W/(rad/s)' 0.6      2.0      'supuesto'   'Hierro + roce, parte lineal. La fase 2 lo reemplaza por mapa'
'motor.perd_cuad'        0.002       'W/(rad/s)2' 0.001   0.004    'supuesto'   'Hierro, parte cuadratica. La fase 2 lo reemplaza por mapa'
'inv.I_pico'             400         'A pico'   400       400      'hoja'       'Bamocar D3 700/400, tabla 1.14 (285 Arms)'
'inv.I_continua'         200         'Arms'     200       200      'hoja'       'Bamocar D3 700/400, tabla 1.14'
'inv.modulacion'         0.98        '-'        0.92      1.00     'supuesto'   'Aprovechamiento del voltaje; calza con el KV en vacio de la hoja'
'inv.perd_fija'          300         'W'        150       500      'supuesto'   'La fase 2 lo reemplaza por mapa'
'inv.perd_lineal'        6           'W/Arms'   4         9        'supuesto'   'Con 285 Arms da 2,0 kW; la hoja dice 4 kW como maximo'
'bat.serie'              100         '-'        100       100      'declarado'  'Planilla: 100S1P Melasta SLPB9675175'
'bat.V_nominal'          3.7         'V'        3.7       3.7      'hoja'       'Por celda'
'bat.V_max'              4.2         'V'        4.2       4.2      'hoja'       'Por celda'
'bat.V_min'              3.0         'V'        3.0       3.0      'hoja'       'Por celda'
'bat.capacidad'          14.1        'Ah'       13.6      14.1     'hoja'       'Tipica; la minima es 13,6'
'bat.R_pack'             0.30        'ohm'      0.22      0.40     'supuesto'   'Celda 2,0 mohm a 1 kHz = 0,20; mas efecto en continua, barras, fusible y contactores'
'bat.I_continua'         280         'A'        280       280      'hoja'       '20C'
'bat.I_pico'             420         'A'        420       420      'hoja'       'Durante 3 s'
'termico.C_motor'         8000        'J/K'      6000      12000    'supuesto'   'Motor + Bamocar: unos 14 kg de motor y 6 kg de inversor por su calor especifico'
'termico.UA_motor'        60          'W/K'      20        150      'supuesto'   'Radiador y bomba sin ensayo: con 60, 2 kW de perdidas suben 33 C'
'termico.UA_pack'         0           'W/K'      0         60       'supuesto'   'Ventilacion del pack. 0 = peor caso, sin ventilar'
'termico.cp_celda'        950         'J/kg/K'   830       1050     'supuesto'   'Calor especifico tipico de celda de litio; la hoja no lo trae'
'ctrl.debilita'           1           '-'        0         1        'supuesto'   '1 = el Bamocar debilita campo (Id < 0) para pasar la velocidad base. Ver NDrive'
'elec.P_aux'             200         'W'        100       350      'supuesto'   'Bomba, ventiladores, VCU y convertidor'
'regla.P_max'            80e3        'W'        80e3      80e3     'regla'      'FSAE 2026 EV.3.3, medida en el Energy Meter'
'regla.V_max'            600         'V'        600       600      'regla'      'FSAE 2026 EV.3.3'
'regla.L_endurance'      22e3        'm'        22e3      22e3     'regla'      'Distancia nominal del endurance'
'ctrl.P_tope'            80e3        'W'        30e3      80e3     'supuesto'   'Tope de potencia que programamos nosotros'
};
T = cell2table(F,'VariableNames',{'nombre','valor','unidad','bajo','alto','estado','fuente'});

for k = 1:2:numel(varargin)          % cambios pedidos solo para esta corrida
    i = find(strcmp(T.nombre,varargin{k}));
    if isempty(i), error('esus_params:nombre','No existe el dato "%s"',varargin{k}); end
    T.valor(i) = varargin{k+1}; T.estado{i} = 'cambiado'; T.fuente{i} = 'Valor forzado en la llamada';
end
P = struct();
for i = 1:height(T)
    c = strsplit(T.nombre{i},'.'); P.(c{1}).(c{2}) = T.valor(i);
end
end
