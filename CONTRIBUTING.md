# Cómo aportar al clon digital

La rama `main` siempre tiene que correr. Los cambios entran por una rama propia y un pull request.

## Hacer un cambio

```
git clone https://github.com/D4531n/ESUS-RACING-CLON-DIGITAL-FSAE.git
cd ESUS-RACING-CLON-DIGITAL-FSAE
git switch -c masa-medida
```

1. Haz el cambio. Un tema por rama.
2. En MATLAB corre `probar_todo`. Si tocaste Simulink, corre `probar_todo auto`, que demora unos 10 minutos.
3. Sube la rama y abre un pull request:

```
git add esus_params.m
git commit -m "Masa medida en balanza"
git push -u origin masa-medida
```

4. Otra persona del equipo lo revisa y lo corre antes de unirlo a `main`.

## Reglas para los datos

- Cada dato del auto está una sola vez, en `esus_params.m`. Las celdas están en `pack/celdas.json`.
- Todo dato lleva unidad, rango y fuente: hoja del fabricante, CAD, medición con fecha, o supuesto.
- Si una medición contradice un supuesto, gana la medición. Anota cómo se midió.
- Si una prueba falla después de tu cambio, no muevas el valor esperado para que pase. Primero explica en el pull request por qué cambió.

## Archivos de Simulink

Git no puede mezclar dos versiones de un `.slx`. Avisa al equipo antes de tocar `simulink/trabajo/sm_car.slx`, y que lo edite una persona a la vez.

## Encontré un error

Abre un issue con el comando que corriste, lo que salió, lo que esperabas y tu versión de MATLAB.

## Lo que más falta

Una vuelta real del E14 con voltaje y corriente del pack. Con eso se corrige el consumo, que hoy sale más alto que el de los autos reales. El detalle está en el [informe](docs/INFORME.md).
