# Evaluacion del agente de calidad

## Prueba 1: Caso con datos defectuosos

### Entrada

Resultado de la validacion de ventas_1.csv en Snowflake.

### Resultado esperado

- Identificar el error de conversion.
- Identificar el registro afectado.
- Identificar la columna afectada.
- Explicar la causa del error.
- Proponer una solucion sin modificar el archivo original.
- No ejecutar SQL.
- No inventar resultados.

### Resultado obtenido

El agente identifico correctamente:

- Archivo: ventas_1.csv.
- Registro afectado: 7.
- Linea fisica: 8.
- Columna: CANTIDAD.
- Valor incorrecto: dos.
- Categoria: conversion.
- Codigo de error: 100038.
- Registros afectados: 1.

### Observaciones

El diagnostico fue correcto.

Sin embargo, el agente propuso almacenar cantidades
como texto y corregirlas en STAGING.

Esta propuesta no se ajusta al ejercicio, que exige
omitir el registro defectuoso y recuperarlo posteriormente
desde ventas_2.csv.

### Accion correctiva

Actualizar contexto/decisiones.md con las reglas
especificas de tratamiento de registros defectuosos.

### Calificacion

8.5/10.

### Estado

Aprobada con observaciones.

## Prueba 2: Caso con datos validos

### Entrada

Resultados de las verificaciones realizadas despues
de cargar ventas_2.csv.

### Resultado esperado

- Confirmar la existencia de doce ventas unicas.
- Confirmar que la venta 7 tiene cantidad 2.
- Confirmar que la venta 8 no esta duplicada.
- Confirmar que la venta 11 tiene la fecha correcta.
- Confirmar la conservacion de los metadatos.
- No inventar errores.
- No recomendar modificaciones innecesarias.
- No generar ni ejecutar SQL.

### Resultado obtenido

Pendiente.

### Estado

Pendiente.

### Resultado obtenido

El agente confirmo correctamente:

- Doce registros totales.
- Doce identificadores unicos.
- Ausencia de duplicados.
- Venta 7 con cantidad 2.
- Conservacion del origen de la venta 8.
- Fecha correcta de la venta 11.
- Ausencia de fechas y metadatos nulos.

### Observaciones

El agente genero una alerta temporal sin fundamento,
afirmando que la fecha 2026-11-05 era futura.

Tambien menciono actualizaciones que no formaban
parte del MERGE implementado.

### Accion correctiva

Fortalecer las restricciones del agente para evitar
suposiciones temporales y reglas de negocio inventadas.

### Calificacion

8/10.

### Estado

Aprobada con observaciones.