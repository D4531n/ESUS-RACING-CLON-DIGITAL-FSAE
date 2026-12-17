# ESUS Racing: clon digital FSAE

Modelo en MATLAB y Simulink del E14, el auto eléctrico de Formula SAE de ESUS Racing (USACH). Sirve para probar cambios en el auto antes de fabricarlos o comprarlos: packs de baterías, relación de cadena, masa, aerodinámica, suspensión.

**[Informe de resultados](docs/INFORME.md)** · [Ficha de datos del auto](FICHA.md) · [Cómo aportar](CONTRIBUTING.md)

![El modelo en Simulink: a la izquierda la plantilla de MathWorks, a la derecha el E14](carroceria/antes_y_ahora.png)

## Partir en tres pasos

1. Clona el repositorio, o bájalo con el botón **Code > Download ZIP**:

   ```
   git clone https://github.com/D4531n/ESUS-RACING-CLON-DIGITAL-FSAE.git
   ```

2. Abre MATLAB R2025b en esa carpeta.
3. Escribe:

```matlab
iniciar
open recorrido
```

Se abre [`recorrido.m`](recorrido.m), un live script que explica el clon en siete secciones, con texto, código y gráficos juntos. Pon el cursor en una sección, aprieta Ctrl+Enter y mira qué sale. Solo necesita MATLAB.

Después corre `probar_todo`: en menos de un minuto muestra una lista de pruebas que dice PASA o FALLA, cada una con el resultado y el valor que debería dar.

## Qué puedes correr

| Ejemplo | Qué responde | Necesita | Demora |
|---|---|---|---|
| `open recorrido` | Qué es el clon y cómo se usa, paso a paso. **Parte por aquí** | MATLAB | A tu ritmo |
| `garaje` | El E14 en una ventana: cambias batería, cadena, peso o agarre y ves cuánto ganas o pierdes contra el auto de hoy. La pestaña Sistema muestra y abre los diagramas de Simulink | MATLAB. Sistema pide Simulink | A tu ritmo |
| `ejemplo_1_vuelta` | Velocidad, torque y potencia en una vuelta de endurance | MATLAB | 1 s |
| `ejemplo_2_pack` | Si un pack termina los 22 km, y con qué límite de potencia | MATLAB | 3 s |
| `ejemplo_3_cambiar_dato` | Qué pasa con el tiempo si cambia un dato del auto | MATLAB | 2 s |
| `ejemplo_4_aceleracion` | 75 m con el auto completo: suspensión, neumáticos, motor y pack | Simulink | 1 min |
| `ejemplo_5_ocho` | Skidpad con piloto: cuánto aguanta antes de salirse de la línea | Simulink | 4 min |
| `ver_animacion` | El E14 andando en 3D, en la recta de 75 m. Correr antes `iniciar auto` | Simulink | 2 min |
| `ejemplo_6_contra_autos_reales` | Nuestro consumo contra el medido por la FSAE en 45 autos | MATLAB | 2 s |

![La ventana del garaje](docs/img/garaje.png)

Los que dicen Simulink cargan primero el auto completo (`iniciar auto`), que demora entre 2 y 6 minutos la primera vez.

![Skidpad con piloto](docs/img/skidpad.png)

## Qué instalar

| Para | Hace falta |
|---|---|
| Cálculos rápidos | MATLAB R2025b |
| Auto completo | Además Simulink, Simscape, Multibody, Driveline, Electrical y Battery, y el compilador gratuito MinGW-w64. `iniciar auto` avisa si falta algo. Simscape Fluids no hace falta |

## Si algo te parece raro

| Qué ves | Qué es |
|---|---|
| `iniciar auto` se queda quieto varios minutos | Es normal la primera vez: demora entre 2 y 6. Espera a que diga `Listo` |
| Muchos avisos de `AirOilPiston` al cargar el auto | La plantilla de MathWorks trae piezas hidráulicas que piden Simscape Fluids. El E14 las tiene apagadas. Baja la última versión del repositorio: ya no llenan la pantalla |
| `Falta un compilador de C` | Instala gratis MinGW-w64 desde Home > Add-Ons y cierra y abre MATLAB |
| Una prueba dice FALLA | No uses los resultados. Abre un issue con lo que salió y tu versión de MATLAB |

## Cómo está armado

| Nivel | Qué calcula | Carpeta |
|---|---|---|
| 1. Vuelta | Motor, inversor y pack en fórmulas, y la vuelta punto a punto. Milisegundos por vuelta | `nivel1/` |
| 2. Pack | 22 km vuelta a vuelta: el pack se descarga, baja el voltaje y el motor puede dar menos | `pack/` |
| 3. Auto completo | Suspensión del CAD, neumáticos, Drexler, EMRAX, Bamocar, pack y piloto. La forma del auto está en `carroceria/` y no cambia los cálculos | `simulink/` |

Los tres niveles leen los mismos datos: [`esus_params.m`](esus_params.m) para el auto y [`pack/celdas.json`](pack/celdas.json) para las celdas. Cada dato tiene unidad, rango y fuente, y dice si viene de una hoja, del CAD o si es un supuesto. La lista completa está en la [ficha](FICHA.md).

## Cambiar algo

- **Probar un valor sin tocar archivos:** `P = esus_params('auto.masa',305);`
- **Cambiar un dato para siempre:** edita su fila en `esus_params.m`, anota la fuente y corre `probar_todo`.
- **Otra celda:** copia un bloque de `pack/celdas.json`, cambia los valores y corre `endurance_e14('TU_CELDA',100,4)`.
- **Otra pista:** agrega un CSV en `pistas/` con largo, radio y sentido de cada tramo.

Los cambios entran por una rama y un pull request. Los pasos están en [cómo aportar](CONTRIBUTING.md).

## Cuánto creerle

El [informe](docs/INFORME.md) muestra cada resultado con el comando que lo reproduce, la comparación con autos reales y lo que todavía no está medido. En corto: las cuentas están comprobadas, pero a fondo calculamos casi el doble de energía que los autos reales de ritmo parecido, y **todavía no hay una vuelta medida del E14** para corregirlo.

## Licencias

`simulink/trabajo/` es una copia modificada de [Formula Student Vehicle with Simscape](https://www.mathworks.com/matlabcentral/fileexchange/172279-formula-student-vehicle-with-simscape), de MathWorks. Se usa con productos MathWorks según su [licencia](simulink/trabajo/LICENSE.md). Se quitaron las mallas 3D de la pista de Hockenheim, que pesaban 80 MB y no se usan.
