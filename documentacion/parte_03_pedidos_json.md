# Parte 3. Pedidos JSON y Snowpipe

La versión original del ejercicio no estaba disponible. Se añadieron los tres archivos JSON por línea de la solicitud y se conservaron la cantidad en texto, la ciudad omitida, el arreglo vacío y la corrección posterior. `RAW.PEDIDOS` conserva el documento en VARIANT, el nombre de archivo, el momento de escaneo y la fila de origen. El stage `STG_PEDIDOS` recibe el primer lote y `STG_PEDIDOS_CONTINUO` recibe los lotes 2 y 3.

El procedimiento de transformación convierte cantidades numéricas en texto, consulta el maestro si falta ciudad y aplica `LATERAL FLATTEN`. El pedido vacío se guarda en su tabla dedicada. Los detalles del pedido incluyen cantidad por precio. Una repetición conserva una sola versión vigente.

## Demostración del pipe

| Lote | Documentos esperados en el archivo | Acumulado esperado en RAW | Destino |
| --- | ---: | ---: | --- |
| 1 | 4 | 4 | COPY desde STG_PEDIDOS |
| 2 | 2 | 6 | PIPE_PEDIDOS desde STG_PEDIDOS_CONTINUO |
| 3 | 2 | 8 | PIPE_PEDIDOS desde STG_PEDIDOS_CONTINUO |

La ingesta automática con un stage interno nombrado está en vista previa para cuentas Snowflake alojadas en AWS. Para otros proveedores se usa `AUTO_INGEST = FALSE` y `ALTER PIPE REFRESH` en la demostración. REFRESH encola archivos recientes sin depender de una integración por eventos. La decisión se toma antes de crear el pipe. [CREATE PIPE](https://docs.snowflake.com/en/sql-reference/sql/create-pipe) · [ALTER PIPE](https://docs.snowflake.com/en/sql-reference/sql/alter-pipe)

Usa V3.4 para comprobar la definición, el estado, la cola y el historial. La recarga de un archivo recientemente procesado se bloquea por metadatos. La deduplicación por fila fuente y la elección de versión en STAGING protegen el detalle si una copia reaparece en RAW. Publica una corrección con un nombre nuevo. Un REFRESH no vuelve a intentar archivos fallidos que el pipe ya registró. Conserva su error y revisa la recuperación con quien administra la ingesta. [Administrar Snowpipe](https://docs.snowflake.com/en/user-guide/data-load-snowpipe-manage)

**Estado** — IMPLEMENTADO_LOCALMENTE y PENDIENTE_EJECUCION. La capacidad real para eventos queda PENDIENTE_VERIFICACION.
