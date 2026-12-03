# Parte 4. Procesamiento incremental

`RAW.STR_PEDIDOS` registra inserciones en la tabla de pedidos. El offset representa la versión de tabla a partir de la cual se ven cambios. Un SELECT permite inspeccionarlos. El INSERT que lee el stream dentro de una transacción de procesamiento consume esos cambios cuando se confirma. Si el trabajo revierte, el offset se conserva. [Streams de Snowflake](https://docs.snowflake.com/en/user-guide/streams-intro)

El stream nace con `SHOW_INITIAL_ROWS = TRUE`. El bloque de arranque consume las filas iniciales antes de reanudar la tarea y garantiza que los pedidos 105 y 106, cargados previamente, se procesen. La tarea usa `WH_CARGA` cada cinco minutos y evalúa si el stream tiene datos. La comprobación de metadatos de Snowflake puede dar un positivo sin filas. En ese caso se consume la ventana sin cambiar pedidos. [SYSTEM$STREAM_HAS_DATA](https://docs.snowflake.com/en/sql-reference/functions/system_stream_has_data)

Un solo procedimiento procesa lote inicial e incremental. La tabla temporal se limita a una llamada y conserva una foto de la versión vigente de cada pedido afectado. Es necesaria para que ambos destinos vean las mismas filas aunque llegue otro archivo entre sentencias. En la misma transacción se sustituye el conjunto de detalles y se añade o retira la entrada de pedidos vacíos. El bloqueo del stream serializa sus consumos. Ejecuta el lote completo manual mientras la tarea está suspendida. [Tablas temporales en procedimientos](https://docs.snowflake.com/en/sql-reference/sql/create-procedure)

El objetivo de `RESUMEN_DIARIO` es de cinco minutos desde STAGING, en línea con la cadencia de la tarea. El tiempo real depende de la carga y la capacidad. [Objetivo de frescura](https://docs.snowflake.com/en/user-guide/dynamic-tables-target-lag)

| Verificación esperada | Resultado en Snowflake |
| --- | --- |
| 105 con dos líneas y 106 con una tras el arranque | PENDIENTE_VERIFICACION |
| 107 con seis unidades y 48 000 COP | PENDIENTE_VERIFICACION |
| 102 con una línea vigente, cuatro unidades y 26 000 COP | PENDIENTE_VERIFICACION |
| Ocho documentos de origen, nueve líneas de detalle y un pedido vacío | PENDIENTE_VERIFICACION |
| Refresco del resumen y ejecución de la tarea confirmados en historial | PENDIENTE_VERIFICACION |

Ejecuta los bloques 4.5A y 4.5B por separado al finalizar. El stream puede quedar obsoleto si se suspende su consumo más allá de la retención aplicable. Revisa su estado antes de retomar la demostración.
