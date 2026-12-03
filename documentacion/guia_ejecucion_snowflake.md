# Guía de ejecución manual de Café Andino

Los scripts están IMPLEMENTADO_LOCALMENTE. Los conteos de esta guía son resultados esperados con los archivos del ejercicio. Guarda el Query ID, la fecha, el rol efectivo y el resultado que obtengas para marcar cada paso como VERIFICADO.

## Preparar Snowsight

1. Ve a **Projects → Workspaces → My Workspace → + Add New → SQL File**. Crea siete archivos SQL con los nombres de los archivos de [snowflake](../snowflake). Pega el contenido de cada archivo local en su homónimo de Snowsight.
2. Pon el cursor en la sentencia o selecciona solo el bloque indicado y pulsa **Run**. Si ejecutas sentencia por sentencia, conserva el orden. Para crear el procedimiento selecciona la sentencia completa, incluida la sección entre signos de dólar. Mantén una misma pestaña y sesión para las tablas temporales, las opciones de caché y las pruebas por rol.
3. Selecciona `SYSADMIN` como rol inicial. Los bloques administrativos indican cuándo usar `SECURITYADMIN`. Para comprobar edición y región, abre tu nombre en Snowsight y elige **View Account Details**. Una persona administradora de la organización también puede consultar `SHOW ACCOUNTS`.
4. Sube cada archivo en **Ingestion → Add Data → Load files into a Stage**. Selecciona el archivo, base `CAFE_ANDINO`, esquema `RAW` y el stage indicado. Usa el nombre original y deja vacía la ruta para guardarlo en la raíz. Comprueba el nombre con `LIST` antes de lanzar la carga.

[Workspaces](https://docs.snowflake.com/en/user-guide/ui-snowsight/workspaces) · [Subir un archivo](https://docs.snowflake.com/en/user-guide/data-load-local-file-system-stage-ui) · [Consultar edición](https://docs.snowflake.com/en/user-guide/organizations-manage-accounts-editions)

## 1. Revisar el entorno

1. En `verificaciones.sql`, ejecuta **V1** como `SYSADMIN`. Comprueba la base, los tres esquemas y ambos warehouses. Los warehouses deben ser XSMALL, con suspensión a 60 segundos y reanudación automática.
2. Para un objeto ausente, ejecuta su paso **1.1–1.4** de `01_entorno.sql` con aprobación. Crea primero la base si falta y luego los esquemas. Repite **V1**. Si una configuración existente difiere, conserva la evidencia y revisa el cambio con la persona responsable.

## 2. Cerrar las cargas por lotes

Usa `SYSADMIN`. Las cargas usan `WH_CARGA`. Las consultas de verificación usan `WH_CONSULTA`, salvo la validación nativa **2.5B**.

1. Ejecuta **V2.1** y **V2.6** en `verificaciones.sql`. Si falta un objeto, ejecuta su bloque **2.2 → 2.3 → 2.4** de `02_cargas_por_lotes.sql` y vuelve a revisar **V2.1**.
2. Si falta evidencia de ventas 1, sube `ventas_1.csv` a `RAW.STG_VENTAS`. Ejecuta **2.5A**. Pega y ejecuta **2.5B** en esa misma pestaña de cargas para usar su tabla temporal. Espera un error para la cantidad `dos` de la venta 7, línea física 8. Si la carga inicial falta, ejecuta **2.6**. Confirma siete ventas únicas con metadatos en **V2.6** y un rechazo en el resultado de COPY. Si ya se cargó, revisa el historial con **V2.6B** antes de repetirla.
3. Sube `ventas_2.csv` al mismo stage. Ejecuta **V2.7A** y confirma las fechas. Ejecuta **2.7** si falta completar el lote. Con **V2.6** y **V2.7B**, espera doce ventas únicas. La 7 debe tener cantidad 2, la 8 debe conservar su archivo anterior y la 11 debe tener fecha 2026-11-05.
4. Sube `ventas_3.csv` al mismo stage. Ejecuta **V2.8A** y confirma los precios 6500, 8000 y 9000 para las ventas 13 a 15. Si un precio aparece nulo, revisa el histórico antes del MERGE. Ejecuta **2.8**, luego **V2.6** y **V2.8B**. Guarda las filas 13 a 15, repite **2.8** como prueba **2.9** y compara. Se esperan cero inserciones y quince ventas únicas con los mismos metadatos.
5. Ejecuta **V2.10** y revisa el historial. Si falta cargar los clientes, sube `clientes.csv` a `RAW.STG_CLIENTES`, comprueba el nombre con **V2.1** y ejecuta **2.10**. Confirma **V2.10** antes de pasar a JSON. Se esperan cinco IDs únicos, datos completos y metadatos sin nulos.

## 3. Transformar JSON y demostrar Snowpipe

Usa `SYSADMIN`. La carga inicial y la transformación usan `WH_CARGA`. Para verificar usa `WH_CONSULTA`. Snowpipe usa cómputo administrado por Snowflake.

1. En `03_pedidos_json.sql` ejecuta **3.1**. Sube `pedidos_1.json` a `RAW.STG_PEDIDOS`, comprueba **V3.1** y ejecuta **3.2**. **V3.2** debe mostrar cuatro documentos.
2. Ejecuta **3.3A** y **3.3B** con la tarea sin crear o suspendida. **V3.3** debe mostrar cinco líneas, el pedido 102 con cantidad 3, el 103 en Medellín por el maestro y el 104 únicamente en `PEDIDOS_SIN_ITEMS`. Si repites **3.3B** en este punto, se conserva el resultado.
3. Revisa `SHOW PIPES` de **V3.4** antes de crear el pipe. Si ya existe, confirma su definición y usa su modo compatible. Antes de la primera creación puedes cambiar `AUTO_INGEST = FALSE` por `TRUE` en la copia de Snowsight si la cuenta está en AWS y admite la vista previa para stages internos nombrados. En Azure, Google Cloud o si la capacidad no está disponible, conserva `FALSE` y elige el modo manual. Ejecuta **3.4A** y revisa el estado con **V3.4**.
4. Sube `pedidos_2.json` a `RAW.STG_PEDIDOS_CONTINUO`. Comprueba **V3.1**. Para modo manual ejecuta **3.4B**. Para eventos, espera al pipe. Revisa **V3.4** hasta observar dos filas cargadas y cero errores. **V3.2** debe sumar seis documentos.
5. En modo manual, repite **3.4B** una vez. Los conteos de **V3.2** deben permanecer iguales. `REFRESH` usa el historial del pipe y la tabla para encolar archivos elegibles subidos en los últimos siete días. Si hubo error, revisa `FIRST_ERROR_MESSAGE` antes de reintentar. Registra `REFRESH` como una demostración manual de encolado.

[CREATE PIPE y vista previa](https://docs.snowflake.com/en/sql-reference/sql/create-pipe) · [ALTER PIPE REFRESH](https://docs.snowflake.com/en/sql-reference/sql/alter-pipe) · [Control de recargas](https://docs.snowflake.com/en/user-guide/data-load-snowpipe-manage)

## 4. Ejecutar la prueba incremental

1. Como `SYSADMIN` con `WH_CARGA`, ejecuta **4.1** de `04_procesamiento_incremental.sql` después de confirmar el lote 2. Ejecuta **V4.1** para observar las filas iniciales de los pedidos 101 a 106.
2. Ejecuta **4.1B** mientras la tarea está suspendida o aún sin crear y el stream tiene filas. Verifica con **V4.3** y **V3.3**. El pedido 105 debe tener dos líneas y el 106 una. El total debe ser de ocho líneas y un pedido vacío. Si el stream ya existe y el SELECT no devuelve filas, comprueba que esta salida ya fue procesada. Si la salida falta, usa **3.3B** con la tarea suspendida para una recuperación aprobada desde RAW y repite las verificaciones.
3. Ejecuta **4.2A**. Con autorización, ejecuta **4.2B** como `SECURITYADMIN` si `SYSADMIN`, dueño de la tarea, aún carece de `EXECUTE TASK` global. Compruébalo con **V6.1**. Vuelve a `SYSADMIN`, ejecuta **4.2C** para reanudar la tarea y **4.3** para crear la tabla dinámica. Si ya existe y está suspendida, reanúdala con autorización mediante el bloque **4.3B**. Revisa **V4.2** y **V4.4B**.
4. Sube `pedidos_3.json` a `RAW.STG_PEDIDOS_CONTINUO`. Ejecuta **4.4** en modo manual o espera la ingesta por eventos. Usa **V3.4** para confirmar dos documentos nuevos. Espera el siguiente ciclo de la tarea y comprueba **V4.2**. En caso de fallo, usa el Query ID y el mensaje del historial. Una transacción revertida conserva los cambios pendientes en el stream.
5. Ejecuta **V4.4A**. Espera ocho documentos, nueve líneas vigentes y un pedido sin ítems. El 107 debe aportar seis Croissant en Medellín. El 102 debe tener una sola línea de Café americano en Cali, cantidad 4 y total 26 000 COP.
6. Espera el refresco y ejecuta **V4.4B**. Espera 4 unidades y 26 000 COP el 5 de noviembre en Cali, y 6 unidades y 48 000 COP el 8 de noviembre en Medellín. El objetivo de cinco minutos de la tabla dinámica se mide desde STAGING. El tiempo total incluye la ingesta y la programación de la tarea.
7. Con aprobación, ejecuta **4.5A** al terminar. Espera que finalice una ejecución en curso, si existe. Ejecuta **4.5B** para suspender la tabla dinámica y confirma ambos estados con **V4.2** y **V4.4B**. La tarea, el refresco y Snowpipe pueden generar créditos de forma independiente.

[Streams y transacciones](https://docs.snowflake.com/en/user-guide/streams-intro) · [Privilegios de tarea](https://docs.snowflake.com/en/sql-reference/sql/execute-task) · [Objetivo de frescura](https://docs.snowflake.com/en/user-guide/dynamic-tables-target-lag)

## 5. Medir rendimiento y costos

1. Con `SYSADMIN` y `WH_CARGA`, ejecuta **5.1** de `05_rendimiento_costos.sql` si el histórico no existe. Ejecuta **V5.1** con `WH_CONSULTA`. Espera cinco millones de IDs únicos, el rango completo de fechas y las tiendas, productos y precios del ejercicio.
2. Pega **V5.2**, **V5.3**, **V5.4**, **V5.4B**, **V5.4C** y **V5.5** de verificaciones en la pestaña de `05_rendimiento_costos.sql` para mantener el historial y parámetros en una sola sesión. Ejecuta **5.2A** y luego **V5.2** dos veces con el mismo texto. Ejecuta **5.2C** y repite **V5.2**. Con aprobación, ejecuta **5.2D** y vuelve a ejecutar **V5.2** inmediatamente después de reanudar. Guarda los cuatro Query ID. Si la primera ejecución ya reutilizó un resultado, anótalo y repite el par inicial con una variante de texto nueva, idéntica entre esas dos ejecuciones.
3. Con aprobación, confirma **5.3A** para XSMALL y mide con **V5.2**. Ejecuta **5.3B** para pasar a SMALL y repite **V5.2**. Mantén `USE_CACHED_RESULT = FALSE` y las mismas condiciones de caché local. Puedes aplicar **5.2D** antes de cada una de las dos medidas para compararlas en frío. Ejecuta **5.3C** para restaurar XSMALL y confirma con **V1**.
4. Ejecuta **5.4A** y **V5.4**. Guarda el Query ID, particiones escaneadas y totales y bytes. Ejecuta **V5.4B** para inspeccionar el estado de clustering. Con aprobación, configura la clave con **5.4B** del script de implementación. El servicio de clustering puede tardar y generar créditos y almacenamiento adicionales. Comprueba el estado con **V5.4B** de verificaciones. Cuando haya evidencia de reorganización, repite **V5.4** con el mismo tamaño y condiciones de caché. Si no hay evidencia, registra la comparación como PENDIENTE_VERIFICACION. Ejecuta **5.4C** si se aprobó suspender el reclustering.
5. En **Monitoring → Query History**, abre cada Query ID y entra a **Query Profile**. Consulta las particiones escaneadas y totales en el operador **TableScan** si lo hay. En **V5.4C** sustituye el literal por el Query ID para consultar particiones, caché local y derrames por operador si tu rol tiene MONITOR u OPERATE en el warehouse. Usa **V5.3** y **V5.5** y completa las plantillas de [parte 5](parte_05_rendimiento_costos.md). Ejecuta **5.5A** para restablecer la sesión. Reserva **5.5B–5.5C** para el cierre, después de la parte 6.

[Caché de resultados](https://docs.snowflake.com/en/user-guide/querying-persisted-results) · [Caché del warehouse](https://docs.snowflake.com/en/user-guide/performance-query-warehouse-cache) · [Query History y Query Profile](https://docs.snowflake.com/en/user-guide/ui-snowsight-activity) · [Estadísticas por operador](https://docs.snowflake.com/en/sql-reference/functions/get_query_operator_stats) · [Clustering automático](https://docs.snowflake.com/en/user-guide/tables-auto-reclustering)

## 6. Configurar seguridad y probar los roles

1. Comprueba la edición en **View Account Details**. Como `SECURITYADMIN` y con aprobación, ejecuta **6.1** de `06_seguridad.sql`. Si los usuarios de prueba existentes aún no pueden activar sus roles, el administrador usa **6.1B**. Ejecuta **V6.1** y revisa grants directos, heredados, futuros y de `PUBLIC`.
2. Confirma en **V2.10** que los cinco clientes están cargados. Ejecuta **6.2A** como `SYSADMIN` con `WH_CARGA`. Con aprobación, ejecuta **6.2B** como `SECURITYADMIN`.
3. En **Enterprise o superior**, ejecuta **6.4A** como `SYSADMIN`. Si a `SYSADMIN` le falta APPLY sobre una política, `SECURITYADMIN` puede otorgar únicamente ese permiso de objeto con **6.4A-APPLY** y aprobación. Revisa **V6.2** y ejecuta **6.4B** si el correo no tiene una política. Ejecuta **V6.4** antes de anexar la política de filas a clientes. Ejecuta **6.5A** solo en las tablas que aún no tengan una política de filas. Repite **V6.2** y, con aprobación, ejecuta **6.5B** como `SECURITYADMIN`.
4. En **Standard**, ejecuta **6.6A** como `SYSADMIN` y **6.6B** como `SECURITYADMIN` con aprobación. Usa **V6.1** para comprobar que análisis carece de acceso directo a las dos tablas base por grants actuales, futuros o heredados. La [parte 6](parte_06_seguridad.md) describe la alternativa y la simulación de la máscara.
5. Ejecuta **V6.3A** e I1 con `R_INGENIERIA` y `WH_CARGA`. Copia y ejecuta I2 e I3 del bloque **6.3A** de implementación en esa misma pestaña, cada una con su `ROLLBACK`. Ejecuta I4 y los DML I5 e I6 de **6.3B** individualmente.
6. Para análisis usa **V6.3B** o **V6.3B-ESTANDAR** con `WH_CONSULTA`. Ejecuta A1–A3. Espera filas de Bogotá en clientes y detalle, y solo el dominio del correo. Ejecuta A4, A5 y el DML A6 de **6.3B** individualmente. Para gerencia usa **V6.3C** con `WH_CONSULTA`. Ejecuta G1–G3 y luego G4, G5 y el DML G6 individualmente. Mantén `USE SECONDARY ROLES NONE` durante las pruebas y revisa el rol primario.
7. Completa los 18 resultados de la [parte 6](parte_06_seguridad.md). Ejecuta **V6.5** para comprobar que ingeniería ve todas las ciudades y correos completos. Si una acción que debía fallar funciona, guarda el Query ID y revisa los grants. Las operaciones DML de prueba tienen un filtro siempre falso.
8. Revisa **V1** para saber qué warehouses siguen activos. Como `SYSADMIN`, con aprobación y con la tarea y la tabla dinámica suspendidas, ejecuta **5.5B** y **5.5C** de forma independiente. Confirma sus estados con **V1** sin lanzar lecturas que los reanuden.

[Masking Policy](https://docs.snowflake.com/en/sql-reference/sql/create-masking-policy) · [Row Access Policy](https://docs.snowflake.com/en/sql-reference/sql/create-row-access-policy) · [POLICY_CONTEXT](https://docs.snowflake.com/en/sql-reference/functions/policy_context) · [Vistas seguras](https://docs.snowflake.com/en/user-guide/views-secure)
