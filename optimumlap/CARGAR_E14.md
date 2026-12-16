# Cargar el E14 en OptimumLap

Son unos 10 valores y una tabla para pegar. Trabaja sobre una copia del proyecto (carpeta `FSAE_ESUS`) para no pisar el vehículo "SIlas".

En **Design**, crea un vehículo nuevo llamado `E14 base 2026-12` y llena:

| Campo | Valor |
|---|---|
| Mass | 318 kg |
| Driven Type | 2WD |
| Downforce Coefficient | -0,171 |
| Drag Coefficient | 0,814 |
| Front Area | 0,779 m² |
| Air Density | 1,162 kg/m³ |
| Tire Radius | 0,27 m |
| Rolling Resistance | 0,015 |
| Longitudinal / Lateral Friction | 1,5 / 1,5 |
| Engine Data | pegar `curva_torque_370V.txt` (65 filas, rpm y N·m) |
| Transmission Type | Sequential, una marcha con relación 1 |
| Final Drive Ratio | 3,2 |
| Drive Efficiency | 90 % |

Corre las tres pistas del proyecto y compara:

| Pista | MATLAB | Aceptable (±1 %) |
|---|---|---|
| Aceleración FSAE | 5,04 s | 4,99 a 5,09 |
| FSAE Autocross Brasil 2019 | 66,32 s | 65,66 a 66,98 |
| 2019 Michigan Endurance | 152,74 s | 151,2 a 154,3 |

Si cambia algún dato en `esus_params.m`, esta tabla queda vieja: los tiempos nuevos salen en `FICHA.md`.
