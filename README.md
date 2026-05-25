# Nota final del estudiante

Aplicacion Flutter para calcular la nota final de un estudiante usando notas y
porcentajes editables.

## Tematica seleccionada

Nota final de estudiante.

## Funciones principales

- Dos vistas: formulario de ingreso y resumen final.
- Formulario con desplazamiento vertical mediante `SingleChildScrollView`.
- Ingreso de estudiante, ramo, observaciones, notas y ponderaciones.
- Mensaje visible indicando que las notas deben estar entre `1.0` y `7.0`.
- Tipo de evaluacion regular o con examen.
- Cuarta nota opcional para examen.
- Porcentajes editables por evaluacion y validacion de suma total `100%`.
- Guardado local con `shared_preferences`.
- Recuperacion automatica de datos al volver a abrir la app.
- Boton para copiar el resumen al portapapeles.
- Boton para generar PDF del resumen.

## Calculos realizados

- Aporte de cada evaluacion:
  `nota * (porcentaje / 100)`.
- Nota final:
  `suma de todos los aportes`.
- Estado final:
  aprobado si la nota final es mayor o igual a la nota minima configurada.
- Puntos faltantes:
  `nota minima - nota final`, con minimo `0`.

## Paquetes usados

- `shared_preferences`: almacenamiento local del formulario.
- `pdf`: construccion del documento PDF.
- `printing`: generacion y uso compartido del PDF en el dispositivo.

## Ejecutar

```powershell
flutter pub get
flutter run -d R9JN80DYFBJ
```
