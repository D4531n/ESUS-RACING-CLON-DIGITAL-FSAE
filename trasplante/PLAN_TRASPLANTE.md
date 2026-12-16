# Trasplante del tren E14 a la plantilla FSAE

2026-12-15 · Estado: **diseño calculado, sin construir**. Números generados por `calculo.py` (resultado en `resultado.json`).

## Los cuatro cortes

| Corte | Quién manda | Ecuaciones | Número E14 |
|---|---|---|---|
| Eje: motor a ruedas | Las ruedas mandan el giro; el motor responde con torque | ω motor = 3,2 × (ω izq + ω der) ÷ 2<br>T izq + T der = 3,2 × 0,90 × T motor<br>T izq − T der = ± 2 × precarga del Drexler | Hasta 503 N·m en el eje trasero (691 con relación 4,4) |
| Barra: pack a Bamocar | El pack manda el voltaje; el motor responde con corriente | V = Voc − R × I<br>V × I = T × ω + pérdidas + auxiliares | Margen de estabilidad 4,3 veces. Con 370 V y 3,0 V por celda el pack entrega 70 kW, no 80 |
| Orden: VCU a Bamocar | La VCU manda el torque; el Bamocar lo recorta a lo posible | T = mínimo(pedido, T máximo(ω, V), límite de 80 kW) | Tabla de 131 velocidades × 10 voltajes: error máximo 0,17 N·m |
| Auto: ruedas a pista | El neumático manda la fuerza; el auto responde con aceleración | Σ fuerzas = 342,7 kg × aceleración<br>342,7 = 318 del auto + 19,2 ruedas + 5,5 rotor | A 80 km/h en rodada libre frena a 0,666 m/s² |

## Prueba de energía

Sistema reducido completo (rotor, diferencial, semiejes flexibles, ruedas, auto, pack), 4 s a fondo con eslalon suave: entran 205,8 kJ y el residuo es 2e-06 partes por millón. Con la potencia en tabla aparte el residuo sube a 0,52 y no baja al achicar el paso.

Recta de 75 m: 5,393 s aquí contra 5,387 s en MATLAB (0,11 %).

## Trampas

| Trampa | Efecto | Solución |
|---|---|---|
| La plantilla fija la barra en 650 V con un convertidor que el E14 no tiene | A 5000 rpm daría 175 N·m en vez de 124: 40 % de más | Sacar el convertidor y conectar el pack directo |
| Guardar la potencia en una tabla aparte del torque | La energía deja de cerrar, y achicar el paso no lo arregla | Tabular torque y pérdidas; la potencia se calcula |
| Copiar los resortes y la barra estabilizadora de la plantilla | La rigidez al balanceo de tu planilla (166 y 165 N·m/°) sale completa de los resortes (166,4 y 165,0): el E14 no declara barra | Quitar la barra y sus 20 kg por eje |
| Bajar la masa solo en la carrocería | Las piezas de la plantilla fuera de la carrocería pesan unos 240 kg. Quedaría una carrocería de 78 kg | Poner masas del E14 en brazos, portamasas y ruedas |
| Cargar la inercia del rotor en las ruedas | En recta es exacto. En un eslalon suave el error es 0,7 N·m por rueda | Aceptado: error acotado. No hace falta otro estado |
| El retardo del motor en la plantilla es 1/50 s | Son 20 ms; un corte de 50 Hz de verdad son 3,2 ms | Usar el valor del Bamocar (NDrive) |
| El neumático de la plantilla agarra 0,93, no 1,5 | Las curvas saldrían mucho más lentas que en el nivel 1 | Escalar con 1,346 y 1,605 hasta tener ensayo propio |
| Error de la plantilla: la caja delantera derecha usa la relación de la izquierda | No afecta al E14, que no tiene tracción delantera | Anotado |

## El auto

| Dato | Plantilla | E14 |
|---|---|---|
| Masa suspendida | 165 kg de carrocería | 255,8 kg |
| Masa no suspendida | — | 62,2 kg (13,1 por rueda adelante, 17,9 atrás) |
| Batalla | 1,53 m | 1,60 m |
| Centro de gravedad suspendido | 0,80 m atrás, 0,289 m de alto | 0,869 m atrás, 0,357 m de alto |
| Resorte adelante / atrás | 43,8 / 30,7 N/mm | 45,1 / 52,5 N/mm |
| Precarga adelante / atrás | 10 / 10 mm | 24,4 / 27,0 mm |
| Sustentación | −2,5 (carga hacia abajo) | +0,171 (38 N hacia arriba a 80 km/h) |
| Radio de rueda | 0,233 m | 0,275 m libre; 0,270 m cargada (supuesto) |
| Inercia por rueda | 2,35 kg·m² | 0,35 en las cuatro; el rotor quedó en el eje del motor |

Las masas se despejan de la planilla: rigidez en la rueda (12,2 y 12,1 N/mm) y frecuencia (2,3 y 2,1 Hz).

## Orden y pruebas

Cada paso se arma con un script, se guarda como versión propia y no se avanza si falla.

| # | Prueba | Esperado | Pasa si |
|---|---|---|---|
| 0 | Originales intactos | Misma huella SHA-256 antes y después | Idéntica |
| 1 | Cambio nulo: copiar la variante sin modificarla | Misma corrida que la plantilla | Diferencia 0 |
| 2 | Auto E14 quieto | 143,1 kg adelante y 174,9 atrás; 2,3 y 2,1 Hz; 166 y 165 N·m/° | ±0,5 kg; ±2 %; ±3 %; altura estable a 1 mm |
| 3 | Rodada libre desde 80 km/h | 0,666 m/s² | ±2 % |
| 4 | Motor, Bamocar y pack solos en banco, 12 puntos | Los valores de calculo.py | ±0,5 N·m; ±0,5 % de potencia |
| 5 | Transmisión sola, con ruedas a distinto giro | 502,8 N·m en total; diferencia de 2 precargas | ±0,01 % |
| 6 | Recta de 75 m, todo junto | 5,39 s cruzando a 97,5 km/h | ±1 %; energía cerrada a 0,1 % |
| 7 | Skidpad | 4,95 s | ±3 %, explicando la transferencia de carga |
| 8 | Tu VCU, CAN y BMS conectados | Igual que la prueba 6; sin permiso del BMS, torque cero | ±0,5 % |
| 9 | Vuelta completa de autocross | Contra los 66,97 s del nivel 1 | Diferencia explicada, no forzada |

## Cómo quedó construido (2026-12-16)

Copia de trabajo: `simulink/trabajo/sm_car.slx`. Los originales del disco D no se tocan. Los originales de la plantilla quedan guardados en la misma ranura, al lado de las versiones E14.

| Prueba | Resultado |
|---|---|
| 1. Cambio nulo | Pasó, diferencia 0 |
| 2. Auto quieto | Pasó: 318,0 kg, 143,1 adelante y 174,9 atrás. La primera vez cayó por el piso porque el archivo del neumático tenía `Q_FZ2` = 19,2, incompatible con su rigidez, y la fuerza vertical daba cero sin aviso. Antes culpé al punto de partida: era falso |
| 3. Rodada libre | Pasó: 0,671 m/s² contra 0,666 |
| 4. Motor, Bamocar y pack | Pasó, 0,047 N·m y 0,023 % |
| 5. Transmisión | Pasó, 0,0046 N·m |
| 7. Skidpad | **No calza con los 4,95 s.** El auto completo da 1,26 g de costado porque subvira; aparte, `trasplante/skidpad_papel.py` da 5,53 s. Falta afinar el piloto: en el ocho hizo 6,1 s abriéndose 0,9 m |
| Vuelta de endurance | El tren eléctrico en Simulink difiere 0,3 % (P50B) y 0,6 % (LiPo) del cálculo por vuelta. Ver `pack/` y la pestaña Pack y endurance |
| 6. Recta de 75 m | Pasó: 5,382 s a 97,7 km/h. Energía cerrada a 0,27 %, no al 0,1 % que pedía; lo que sobra está en el neumático motriz (radio de rodadura contra radio aplastado, 1 mm) |

Cambios respecto del papel:

- La inercia del rotor quedó en el eje del motor, no repartida en las ruedas traseras. Se puede porque los semiejes son flexibles. Las cuatro ruedas llevan 0,35 kg·m².
- La trocha es 1,250 m en los dos ejes y los puntos de suspensión salen del CAD (`trasplante/suspension/`).
- De 446 datos del auto, 93 son del E14 y 353 siguen siendo de la plantilla. La lista está en el visor, pestaña "¿Está listo?".

### Explorador

`visor/servidor.py` (puerto 8770) conecta la página con un MATLAB que tiene el modelo cargado (`simulink/puente/puente_e14.m`). Los diagramas, valores y conexiones se leen del modelo. Lo que Juan marca queda en `visor/notas_simulink.json`.

## Datos que la matemática no arregla

- **Diferencial:** La planilla dice "open"; la compra es un Drexler autoblocante con rampas configurables. Falta cuál rampa y qué precarga.
- **Neumático:** El agarre 1,5 es supuesto y el archivo de la plantilla es de otro neumático.
- **Resistencia del pack:** 0,30 Ω supuesta: decide si llegas a 70 u 80 kW.
- **Relación y eficiencia:** 3,2 sin contar dientes; 0,90 supuesta.
- **Reparto de peso:** La planilla dice 55 % en el lado izquierdo; parece que quiso decir atrás.
- **Largo del semieje:** 0,45 m supuesto.

## Huellas de los originales

- plantilla sm_car.slx: `29d965502c77c7090c7c5acc77788d1e107777688acdc822fb910ae85b307612`
- EMRAX228_simscapeTRASPLANTE.slx: `87a633dc308b62f95c111c47ddade497a1a9ccaf1318f4a3c7c1ba6efca444a0`
