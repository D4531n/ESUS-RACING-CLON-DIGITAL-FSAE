# ¿Se le puede creer al clon del E14?

Este informe es para revisarlo corriéndolo. Cada afirmación trae el comando que la reproduce. Los números salen con los datos del repositorio al 16 de diciembre de 2026.

## Respuesta corta

- **Las cuentas están bien hechas.** Tres métodos distintos dan lo mismo, y la energía cuadra dentro de 0,3 %.
- **El modelo todavía no se ha comparado con una vuelta real del E14.** No tenemos registros de voltaje y corriente del auto andando. Es lo que falta para confiar en el valor exacto.
- **Para elegir el pack sirve como caso pesimista.** A ritmo lento calculamos lo mismo que gastan los autos reales. A fondo calculamos casi el doble. El error va hacia el lado seguro, pero puede hacer comprar celdas de más.

## Revísalo en tu computador

```matlab
iniciar
probar_todo             % cálculos, menos de 1 minuto
probar_todo electrico   % agrega motor, inversor y pack en Simulink
probar_todo auto        % agrega el auto completo, unos 10 minutos
```

Para probar que las pruebas no dicen PASA a todo, cambia algo a propósito. Por ejemplo, pon la masa en 400 kg en `esus_params.m`: la primera prueba tiene que fallar.

## Qué se comprobó

| Comprobación | Resultado | Contra qué |
|---|---|---|
| Vuelta de autocross con el auto antiguo | 63,44 s | 63,38 s en OptimumLap |
| Vuelta de endurance Michigan con el auto antiguo | 147,47 s | 146,45 s en OptimumLap |
| 75 m desde detenido | 5,387 s | 5,391 s integrando en el tiempo con ode45 |
| Skidpad | 4,949 s | 4,956 s con la fórmula a mano |
| Energía de una vuelta con P50B 100S4P | 0,5911 kWh en Simulink | 0,5916 kWh en el cálculo rápido |
| Peso del auto completo en Simulink | 318,0 kg | 318 kg en la planilla |
| 75 m con el auto completo | 5,39 s | 5,39 s en el cálculo rápido |
| Rodada libre a 75 km/h, auto completo | frena a 0,628 m/s² | 0,62 m/s² con la fórmula a mano |
| Balance de energía en esa corrida | 0,28 % de error | 0 % |

Ojo con lo que prueba cada fila. OptimumLap, ode45 y Simulink son programas distintos, pero usan los mismos datos del auto. Que coincidan demuestra que no hay errores de cálculo. No demuestra que los datos sean los del auto real.

## Contra autos reales

La FSAE publica la energía que midió en cada auto durante el endurance. Juntamos 45 autos que terminaron las 22 vueltas en Michigan en 2022, 2025 y 2026, y los comparamos con el nuestro al mismo ritmo.

![Consumo contra autos reales](img/consumo_oficial.png)

| Límite de potencia | Ritmo calculado | Calculamos | Autos reales de ese ritmo (mediana) | Diferencia |
|---|---|---|---|---|
| 10 kW | 85 s/km | 3,7 kWh | 3,7 kWh | igual |
| 16 kW | 81 s/km | 4,9 kWh | 3,8 kWh | 30 % más |
| 26 kW | 78 s/km | 6,3 kWh | 4,1 kWh | 54 % más |
| Sin límite | 76 s/km | 7,8 kWh | 4,1 kWh | 89 % más |

Mientras más a fondo, más exageramos. Hay tres causas probables: el cálculo no recupera energía al frenar, supone un piloto que acelera hasta el último punto antes de frenar, y usa un agarre en curva conservador. El trazado es el de 2019, así que los ritmos tampoco son idénticos.

**Qué significa:** las distancias y los límites de potencia de este informe son el caso pesimista. El auto real debería gastar menos.

Reproducir: `ejemplo_6_contra_autos_reales`. Fuentes, tablas *Energy Meter*: [2022](https://www.fsaeonline.com/CompResources/2022/1eed5fd6-ae07-4aac-a9e2-58358188140d/FSAE_MI6_E_2022_results.pdf), [2025](https://www.fsaeonline.com/CompResources/2025/8f030a58-d9e4-49b8-bc83-6ca16c7ce715/FSAE_2025_MI6_results.pdf) y [2026](https://www.fsaeonline.com/CompResources/2026/07af50d8-cbb6-4b9b-aaf8-5ff6a7e44057/FSAE_2026_MI6_results.pdf).

## Qué dice sobre el cambio de pack

El objetivo es reemplazar las LiPo Melasta, que están en mal estado, por celdas cilíndricas Molicel. Endurance de 22 km en la pista de Michigan 2019, dejando 10 % de carga:

| Pack | Energía | Masa de celdas | A fondo llega a | Límite para terminar | Tiempo total | Celdas suben |
|---|---|---|---|---|---|---|
| Melasta 100S1P (actual, como nueva) | 5,2 kWh | 26,6 kg | 14,9 km | 15,6 kW | 29,7 min | 18 °C |
| P50B 100S3P | 5,4 kWh | 21,3 kg | 14,7 km | 15,4 kW | 29,7 min | 42 °C |
| **P50B 100S4P** | **7,2 kWh** | **28,4 kg** | **19,5 km** | **26,2 kW** | **28,5 min** | **53 °C** |
| P45B 100S4P | 6,5 kWh | 28,0 kg | 17,3 km | 20,9 kW | 29,0 min | 46 °C |
| P50B 114S4P | 8,2 kWh | 32,4 kg | 21,7 km | 36,0 kW | 28,2 min | 59 °C |
| P50B 100S5P | 9,0 kWh | 35,5 kg | 22 km | no necesita | 28,1 min | 61 °C |

**Recomendación: P50B en 100S4P.** Mantiene el voltaje actual (420 V lleno), suma 2 kWh y deja el auto unos 6 kg más pesado. El límite de potencia cuesta 3 s por vuelta de 2,2 km frente a ir a fondo.

Cuatro condiciones antes de comprar:

1. **Medir una vuelta real.** Si el E14 gasta como los autos de su ritmo, unos 4,1 kWh, el 100S3P de 5,4 kWh también terminaría, con 100 celdas menos. Si gasta como dice el cálculo, hace falta el 100S4P.
2. **Necesita refrigeración.** La columna "celdas suben" supone que no se enfrían. Partiendo a 25 °C, 53 °C más dan 78 °C, y la regla EV.7.5.2 permite 60 °C.
3. **Los módulos caben en la regla EV.5.1.1** (120 V, 6 MJ y 12 kg) con hasta 19 celdas en serie por módulo, o sea 6 módulos. Falta el diseño mecánico y la protección de cada celda en paralelo (EV.6.6.3).
4. **Las LiPo de la tabla están calculadas como nuevas.** Las nuestras están degradadas, así que el auto de hoy rinde menos que esa fila.

Reproducir: `ejemplo_2_pack` para un pack, `comparar_packs` para la tabla completa.

## Cuánto puede cambiar

Varios datos del auto son supuestos. Se movieron todos a la vez, cada uno dentro de su rango, en 100 combinaciones:

| P50B 100S4P | Bajo (5 %) | Centro | Alto (95 %) |
|---|---|---|---|
| Distancia a fondo | 18,7 km | 19,5 km | 20,9 km |
| Consumo por vuelta a fondo | 0,71 kWh | 0,76 kWh | 0,80 kWh |
| Límite para terminar | 23,8 kW | 25,8 kW | 28,0 kW |

En las mismas 100 combinaciones, las LiPo llegan a entre 14,2 y 16,6 km. La ventaja del pack nuevo no depende de los supuestos. Reproducir: `[T,r] = incertidumbre('P50B',100,4)`.

Dos detalles de la tabla de packs. El límite de potencia se ajusta para gastar el 90 % de cada pack, así que la energía total siempre calza con su tamaño. Y varios llegan justo a 19,5 o 21,7 km porque el cálculo no parte una vuelta con menos de 5 % de carga.

## Lo que falta medir

| Dato | Hoy se usa | Cómo se mide |
|---|---|---|
| Consumo real de una vuelta | Nada | Registrar voltaje y corriente del pack en una vuelta conocida |
| Relación de cadena | 3,2 (planilla) | Contar dientes de piñón y corona |
| Constante de torque del motor | 0,64 N·m/A (hoja EMRAX) | Corriente y torque medidos. El CAN usa 0,53 y no encontramos de dónde salió |
| Agarre de los neumáticos | 1,25 en el endurance y 1,5 en las otras pruebas | Skidpad cronometrado. El auto completo aguanta 1,2 g, no 1,5 |
| Resistencia de las celdas | Hoja de datos | Ciclo de descarga con 4 celdas en paralelo |
| Temperatura de las celdas | Sin enfriamiento | Termocupla en un módulo de prueba |

La primera fila es la más importante. Con una sola vuelta registrada, esta página pasa de "las cuentas están bien" a "el modelo acierta con tanto error".

## Límites del auto completo en Simulink

El auto completo parte de una plantilla de MathWorks. De los 328 valores numéricos que describen la plantilla, 110 ya son del E14: masas, puntos de suspensión del CAD, resortes, frenos y aerodinámica. El motor, el Bamocar, el pack y el Drexler son bloques propios. El resto sigue siendo de la plantilla, por ejemplo las inercias de varias piezas de la suspensión.

Además hay cuatro cosas que resolver con el equipo:

- **Relación entre resorte y rueda:** el CAD da 0,44 y la planilla dice 0,52. El modelo usa la del CAD.
- **Suspensión trasera:** con los puntos del CAD, la rueda abre su caída al comprimirse y el centro de balanceo queda 260 mm bajo el suelo.
- **Diferencial:** el Drexler cotizado es autoblocante. La planilla dice *open*.
- **Neumático:** es el de la plantilla, escalado al tamaño y agarre supuestos del nuestro. No hay ensayo propio.

Por eso el auto completo sirve para aceleración, energía y consumo, pero todavía no para afinar la suspensión.

## Por qué corre rápido

Se optimizó para que cualquiera pueda probar ideas sin esperar. Los tiempos son del mismo computador, con 4 hilos para MATLAB.

| Cálculo | Antes | Ahora | Qué cambió |
|---|---|---|---|
| Mapa del motor | 151 ms | 20 ms | Se resuelve la ecuación en vez de probar 65.000 combinaciones |
| Endurance de 22 km | 1,5 s | 0,3 s | La vuelta se detiene cuando ya convergió |
| Buscar el límite de potencia | 15 s | 1 s | Los mapas del motor se reutilizan |
| Una vuelta del tren eléctrico en Simulink | 52 s | 10 s | Temperaturas con 2 masas en vez de un circuito de agua de 150 estados |
| Auto completo con piloto, por segundo simulado | 44 s | 7 s | Piloto sin saltos: el solver dejó de reiniciarse |

La física quedó igual: antes y después de optimizar, los 75 m dan 5,379 y 5,387 s, y la rodada libre frena a 0,628 m/s² en los dos casos.
