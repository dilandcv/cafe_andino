# Parte 5. Rendimiento y costos

El histórico sintético usa GENERATOR y cinco millones de IDs consecutivos. El CTAS con `IF NOT EXISTS` evita recrear o agregar registros en una segunda ejecución. La generación distribuye las fechas a lo largo del rango y mantiene precios, ciudades y productos del ejercicio.

El caché de resultados puede devolver un resultado persistido cuando la consulta es igual y las condiciones permiten reutilizarlo. El caché local del warehouse almacena datos escaneados y se pierde al suspenderlo. `USE_CACHED_RESULT = FALSE` desactiva la reutilización del resultado, con el caché local aún disponible si el warehouse sigue activo. La fracción `PERCENTAGE_SCANNED_FROM_CACHE` mide el caché local. Usa V5.3 para tiempos y bytes por consulta y V5.4C para caché local, particiones y derrames por operador. Inspecciona Query Profile para identificar reutilización del resultado. [Resultados persistidos](https://docs.snowflake.com/en/user-guide/querying-persisted-results) · [Caché local](https://docs.snowflake.com/en/user-guide/performance-query-warehouse-cache) · [Estadísticas por operador](https://docs.snowflake.com/en/sql-reference/functions/get_query_operator_stats)

## Registrar las mediciones

| Escenario | Query ID | Tiempo total (ms) | Bytes escaneados | Caché utilizado | Observaciones |
| --- | --- | --- | --- | --- | --- |
| Primera ejecución | | | | | |
| Segunda ejecución inmediata | | | | | |
| Caché de resultados desactivado | | | | | |
| Después de suspender y reanudar | | | | | |
| XSMALL con resultado persistido desactivado | | | | | |
| SMALL con resultado persistido desactivado | | | | | |

Un warehouse mayor puede ayudar si el perfil muestra trabajo paralelo, presión de memoria o derrames. Pasar de XSMALL a SMALL puede costar más sin mejorar lo suficiente si dominan la compilación, la cola de aprovisionamiento o la lectura de un conjunto que se puede podar con un mejor filtro. Compara tiempo, trabajo ejecutado y costo antes de decidir. Restaura XSMALL tras el ejercicio.

## Comparar clustering

| Escenario | Query ID | Microparticiones escaneadas | Microparticiones totales | Bytes | Profundidad y notas |
| --- | --- | --- | --- | --- | --- |
| Noviembre de 2026 antes del clustering | | | | | |
| Noviembre de 2026 después del clustering | | | | | |

El reclustering puede tardar y consumir créditos. Una clave de fecha puede reducir la lectura si organiza las microparticiones filtradas. El beneficio depende de la distribución y de las consultas. Compara con un mismo filtro, tamaño y estado de caché. La suspensión de los warehouses y el servicio de clustering son controles separados. [Clustering automático](https://docs.snowflake.com/en/user-guide/tables-auto-reclustering)

## Analizar las tres operaciones más lentas

| Puesto | Query ID y operación | Tiempo, cola, bytes, particiones, derrames | Hipótesis respaldada por el perfil | Cambio concreto y repetición de control |
| --- | --- | --- | --- | --- |
| 1 | | | | |
| 2 | | | | |
| 3 | | | | |

Considera un filtro de intervalo sobre fecha si el perfil indica poda pobre. Si predominan los derrames, compara un mayor tamaño o una agregación más temprana. Si predomina la cola, investiga disponibilidad y concurrencia. Conserva el Query ID de la prueba y mide de nuevo con el mismo protocolo.

**Estado** — SQL IMPLEMENTADO_LOCALMENTE. Mediciones y costos PENDIENTE_EJECUCION.
