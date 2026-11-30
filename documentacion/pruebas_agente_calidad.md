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
