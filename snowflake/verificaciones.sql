-- Consultas de solo lectura. Ejecutar los bloques indicados en la guía.
-- V1: la base debe tener RAW, STAGING y ANALYTICS. Ambos warehouses son XSMALL.
USE ROLE SYSADMIN;
SELECT CURRENT_ROLE();
SHOW DATABASES LIKE 'CAFE_ANDINO';
SHOW SCHEMAS IN DATABASE CAFE_ANDINO;
SHOW WAREHOUSES LIKE 'WH_%';

-- V2.1: objetos registrados para los CSV.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CONSULTA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

SHOW TABLES IN SCHEMA RAW;
DESCRIBE TABLE RAW.VENTAS;
DESCRIBE TABLE RAW.CLIENTES;
DESCRIBE FILE FORMAT RAW.FF_CSV;
SHOW STAGES IN SCHEMA RAW;
DESCRIBE STAGE RAW.STG_VENTAS;
DESCRIBE STAGE RAW.STG_CLIENTES;
LIST @RAW.STG_VENTAS;
LIST @RAW.STG_CLIENTES;

-- 2.5B: validación nativa sin carga. Seleccionar en la misma sesión que creó TMP.
-- Esperado: conversión de CANTIDAD en el registro 7, línea física 8.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CARGA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

COPY INTO RAW.TMP_VENTAS_VALIDACION
FROM @RAW.STG_VENTAS
FILES = ('ventas_1.csv')
FILE_FORMAT = (FORMAT_NAME = 'CAFE_ANDINO.RAW.FF_CSV')
VALIDATION_MODE = RETURN_ERRORS;

-- V2.6: línea base y metadatos. Esperado por etapa: 7, luego 12, luego 15.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CONSULTA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

SELECT COUNT(*) AS filas, COUNT(DISTINCT id_venta) AS ids_unicos,
       COUNT_IF(archivo_origen IS NULL OR fecha_carga IS NULL) AS sin_metadatos
FROM RAW.VENTAS;

SELECT id_venta, COUNT(*) AS filas
FROM RAW.VENTAS GROUP BY id_venta
HAVING COUNT(*) > 1 OR id_venta IS NULL;

-- V2.6B: historial de COPY de ventas si la carga inicial ya existía.
SELECT FILE_NAME, STATUS, ROW_COUNT, ERROR_COUNT, LAST_LOAD_TIME
FROM TABLE(INFORMATION_SCHEMA.COPY_HISTORY(
    TABLE_NAME => 'CAFE_ANDINO.RAW.VENTAS',
    START_TIME => DATEADD(day, -14, CURRENT_TIMESTAMP())
))
ORDER BY LAST_LOAD_TIME DESC;

-- V2.7A: examinar fechas antes del MERGE. La venta 11 es 2026-11-05.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CONSULTA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

SELECT $1 AS id_venta, $2 AS fecha_original,
       COALESCE(TRY_TO_DATE($2, 'YYYY-MM-DD'), TRY_TO_DATE($2, 'DD/MM/YYYY')) AS fecha_convertida
FROM @RAW.STG_VENTAS/ventas_2.csv (FILE_FORMAT => 'CAFE_ANDINO.RAW.FF_CSV');

-- V2.7B: 7 tiene cantidad 2. 8 conserva ventas_1.csv. 11 tiene fecha 2026-11-05.
SELECT id_venta, fecha, cantidad, archivo_origen, fecha_carga
FROM RAW.VENTAS WHERE id_venta IN (7, 8, 11) ORDER BY id_venta;

-- V2.8A: verificar un precio válido, no nulo y sin conflictos por fila fuente.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CONSULTA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

WITH precios AS (
    SELECT producto, MIN(precio_unit) AS precio_unit
    FROM RAW.VENTAS
    GROUP BY producto
    HAVING COUNT(*) = COUNT(precio_unit)
       AND COUNT(DISTINCT precio_unit) = 1
       AND MIN(precio_unit) > 0
)
SELECT f.$1::INT AS id_venta, f.$4::VARCHAR AS producto, p.precio_unit
FROM @RAW.STG_VENTAS/ventas_3.csv (FILE_FORMAT => 'CAFE_ANDINO.RAW.FF_CSV') f
LEFT JOIN precios p ON p.producto = f.$4
WHERE f.METADATA$FILENAME = 'ventas_3.csv'
ORDER BY id_venta;

-- V2.8B y 2.9: comparar antes y después de repetir 2.8.
SELECT id_venta, cantidad, precio_unit, archivo_origen, fecha_carga
FROM RAW.VENTAS WHERE id_venta IN (13, 14, 15) ORDER BY id_venta;

-- V2.10: cinco filas/IDs, sin nulos de clave, ciudad o metadatos.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CONSULTA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

SELECT COUNT(*) AS filas, COUNT(DISTINCT id_cliente) AS ids_unicos,
       COUNT_IF(id_cliente IS NULL OR nombre IS NULL OR correo IS NULL
                OR ciudad IS NULL OR nivel IS NULL
                OR archivo_origen IS NULL OR fecha_carga IS NULL) AS incompletos
FROM RAW.CLIENTES;

SELECT id_cliente, COUNT(*) AS filas
FROM RAW.CLIENTES GROUP BY id_cliente
HAVING COUNT(*) > 1 OR id_cliente IS NULL;

SELECT FILE_NAME, STATUS, ROW_COUNT, ERROR_COUNT, LAST_LOAD_TIME
FROM TABLE(INFORMATION_SCHEMA.COPY_HISTORY(
    TABLE_NAME => 'CAFE_ANDINO.RAW.CLIENTES',
    START_TIME => DATEADD(day, -7, CURRENT_TIMESTAMP())
))
ORDER BY LAST_LOAD_TIME DESC;

-- V3.1: inspección de archivos y objetos. Los JSON se suben a la raíz de su stage.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CONSULTA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

SELECT CURRENT_REGION();
DESCRIBE FILE FORMAT RAW.FF_JSON;
DESCRIBE TABLE RAW.PEDIDOS;
LIST @RAW.STG_PEDIDOS;
LIST @RAW.STG_PEDIDOS_CONTINUO;

-- V3.2: por archivo se esperan 4, 2 y 2 documentos, respectivamente.
SELECT archivo_origen, COUNT(*) AS documentos,
       COUNT_IF(documento IS NULL OR NOT IS_OBJECT(documento) OR fecha_carga IS NULL
                OR fila_archivo IS NULL) AS invalidos
FROM RAW.PEDIDOS GROUP BY archivo_origen ORDER BY archivo_origen;

SELECT archivo_origen, fila_archivo, COUNT(*) AS copias
FROM RAW.PEDIDOS GROUP BY archivo_origen, fila_archivo HAVING COUNT(*) > 1;

-- V3.3: tras el lote 1, 5 líneas y el 104 sin ítems. Tras el lote 2, 8 líneas.
-- En la versión inicial, 102 tiene cantidad 3 y 103 usa la ciudad del maestro.
SELECT pedido_id, fecha, ciudad, producto, cantidad, precio, total_linea
FROM STAGING.PEDIDOS_DETALLE ORDER BY pedido_id, producto;
SELECT pedido_id, fecha, id_cliente FROM STAGING.PEDIDOS_SIN_ITEMS ORDER BY pedido_id;

SELECT d.pedido_id, d.ciudad AS ciudad_detalle, c.ciudad AS ciudad_maestro,
       COUNT(*) AS lineas
FROM STAGING.PEDIDOS_DETALLE d
JOIN RAW.CLIENTES c ON c.id_cliente = d.id_cliente
WHERE d.pedido_id = 103
GROUP BY d.pedido_id, d.ciudad, c.ciudad;

-- V3.4: estado, definición e historial del pipe. Ejecución asíncrona.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CONSULTA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

SHOW PIPES LIKE 'PIPE_PEDIDOS' IN SCHEMA RAW;
DESCRIBE PIPE RAW.PIPE_PEDIDOS;
SELECT PARSE_JSON(SYSTEM$PIPE_STATUS('CAFE_ANDINO.RAW.PIPE_PEDIDOS')) AS estado;

SELECT FILE_NAME, PIPE_NAME, STATUS, ROW_COUNT, ERROR_COUNT, FIRST_ERROR_MESSAGE, LAST_LOAD_TIME
FROM TABLE(INFORMATION_SCHEMA.COPY_HISTORY(
    TABLE_NAME => 'CAFE_ANDINO.RAW.PEDIDOS',
    START_TIME => DATEADD(day, -7, CURRENT_TIMESTAMP())
))
ORDER BY LAST_LOAD_TIME DESC;

-- V4.1: leer el stream no lo consume. Con tareas activas puede cambiar entre consultas.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CONSULTA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

SHOW STREAMS LIKE 'STR_PEDIDOS' IN SCHEMA RAW;
SELECT SYSTEM$STREAM_HAS_DATA('CAFE_ANDINO.RAW.STR_PEDIDOS') AS hay_datos;
SELECT documento:pedido_id::NUMBER AS pedido_id, archivo_origen,
       METADATA$ACTION AS accion
FROM RAW.STR_PEDIDOS ORDER BY pedido_id;

-- V4.2: estado e historial. Buscar SUCCEEDED o el error de la ejecución.
SHOW TASKS LIKE 'TASK_PEDIDOS_DETALLE' IN SCHEMA STAGING;
SELECT NAME, STATE, SCHEDULED_TIME, COMPLETED_TIME, QUERY_ID, ERROR_CODE, ERROR_MESSAGE
FROM TABLE(INFORMATION_SCHEMA.TASK_HISTORY(
    SCHEDULED_TIME_RANGE_START => DATEADD(hour, -2, CURRENT_TIMESTAMP()),
    TASK_NAME => 'TASK_PEDIDOS_DETALLE', RESULT_LIMIT => 100
))
WHERE DATABASE_NAME = 'CAFE_ANDINO' AND SCHEMA_NAME = 'STAGING'
ORDER BY SCHEDULED_TIME DESC;

-- V4.3: comprobar 105 y 106 tras el consumo de arranque y antes de subir pedidos_3.
SELECT pedido_id, COUNT(*) AS lineas
FROM STAGING.PEDIDOS_DETALLE WHERE pedido_id IN (105, 106)
GROUP BY pedido_id ORDER BY pedido_id;

-- V4.4A: totales finales 8/9/1. El 102 tiene una sola línea, cantidad 4 y 26000 COP.
SELECT (SELECT COUNT(*) FROM RAW.PEDIDOS) AS documentos,
       (SELECT COUNT(*) FROM STAGING.PEDIDOS_DETALLE) AS detalle,
       (SELECT COUNT(*) FROM STAGING.PEDIDOS_SIN_ITEMS) AS sin_items;

SELECT pedido_id, COUNT(*) AS lineas, SUM(cantidad) AS unidades, SUM(total_linea) AS ingresos
FROM STAGING.PEDIDOS_DETALLE
WHERE pedido_id IN (102, 107) GROUP BY pedido_id ORDER BY pedido_id;

SELECT pedido_id, fecha, ciudad, producto, cantidad, precio, total_linea
FROM STAGING.PEDIDOS_DETALLE WHERE pedido_id IN (102, 107)
ORDER BY pedido_id, producto;

SELECT s.pedido_id
FROM STAGING.PEDIDOS_SIN_ITEMS s JOIN STAGING.PEDIDOS_DETALLE d
    ON d.pedido_id = s.pedido_id;

-- V4.4B: esperar al refresco. Esperado (4, 26000) y (6, 48000), respectivamente.
SELECT fecha, ciudad, producto, unidades, ingresos
FROM ANALYTICS.RESUMEN_DIARIO
WHERE (fecha = DATE '2026-11-05' AND ciudad = 'Cali' AND producto = 'Café americano')
   OR (fecha = DATE '2026-11-08' AND ciudad = 'Medellín' AND producto = 'Croissant')
ORDER BY fecha;

SHOW DYNAMIC TABLES LIKE 'RESUMEN_DIARIO' IN SCHEMA ANALYTICS;
SELECT NAME, STATE, STATE_MESSAGE, REFRESH_START_TIME, REFRESH_END_TIME, QUERY_ID
FROM TABLE(INFORMATION_SCHEMA.DYNAMIC_TABLE_REFRESH_HISTORY(
    NAME => 'CAFE_ANDINO.ANALYTICS.RESUMEN_DIARIO', RESULT_LIMIT => 10
))
ORDER BY REFRESH_START_TIME DESC;

-- V5.1: comprobar el histórico. Hacerlo antes de preparar la prueba de caché.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CONSULTA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA ANALYTICS;

SELECT COUNT(*) AS filas, COUNT(DISTINCT id_venta) AS ids_unicos,
       MIN(fecha) AS inicio, MAX(fecha) AS fin,
       MIN(cantidad) AS cantidad_min, MAX(cantidad) AS cantidad_max
FROM ANALYTICS.VENTAS_HISTORICO;

SELECT tienda, producto, MIN(precio_unit) AS precio_min, MAX(precio_unit) AS precio_max
FROM ANALYTICS.VENTAS_HISTORICO
GROUP BY tienda, producto ORDER BY tienda, producto;

-- V5.2: misma consulta y mismo texto en todos los escenarios. Contexto de 5.2A.
SELECT DATE_TRUNC('MONTH', fecha)::DATE AS mes, tienda, SUM(cantidad * precio_unit) AS ingresos
FROM CAFE_ANDINO.ANALYTICS.VENTAS_HISTORICO
WHERE fecha >= DATE '2026-01-01' AND fecha < DATE '2027-01-01'
GROUP BY mes, tienda
ORDER BY mes, tienda;

-- V5.3: tiempos y bytes de las mediciones de esta hoja.
SELECT query_id, query_tag, warehouse_size, total_elapsed_time AS tiempo_ms,
       bytes_scanned, queued_provisioning_time, execution_time, start_time
FROM TABLE(CAFE_ANDINO.INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT => 500))
WHERE query_tag IN ('CAFE_ANDINO_P5_CACHE', 'CAFE_ANDINO_P5_TAMANO', 'CAFE_ANDINO_P5_CLUSTER')
  AND query_type = 'SELECT' AND execution_status = 'success'
  AND UPPER(query_text) LIKE '%FROM CAFE_ANDINO.ANALYTICS.VENTAS_HISTORICO%'
ORDER BY start_time;

-- V5.4: ejecutar solo este SELECT antes y después del clustering.
SELECT tienda, SUM(cantidad * precio_unit) AS ingresos
FROM CAFE_ANDINO.ANALYTICS.VENTAS_HISTORICO
WHERE fecha >= DATE '2026-11-01' AND fecha < DATE '2026-12-01'
GROUP BY tienda
ORDER BY tienda;

-- V5.4B: revisar profundidad y solapamiento antes y después del clustering.
SELECT PARSE_JSON(SYSTEM$CLUSTERING_INFORMATION(
    'CAFE_ANDINO.ANALYTICS.VENTAS_HISTORICO', '(FECHA)'
)) AS clustering;

-- V5.4C: sustituir el literal por el Query ID capturado en V5.3 o V5.5.
-- Las filas con pruning corresponden al escaneo. Revisar todos los operadores para derrames.
SELECT operator_type,
       operator_statistics:pruning:partitions_scanned::NUMBER AS particiones_escaneadas,
       operator_statistics:pruning:partitions_total::NUMBER AS particiones_totales,
       operator_statistics:io:bytes_scanned::NUMBER AS bytes_del_operador,
       operator_statistics:io:percentage_scanned_from_cache::FLOAT AS fraccion_cache_local,
       operator_statistics:spilling:bytes_spilled_local_storage::NUMBER AS derrame_local,
       operator_statistics:spilling:bytes_spilled_remote_storage::NUMBER AS derrame_remoto
FROM TABLE(GET_QUERY_OPERATOR_STATS('<query_id>'))
ORDER BY operator_id;

-- V5.5: las tres operaciones medidas más lentas de la parte 5 en esta sesión.
SELECT query_id, query_tag, query_text, total_elapsed_time AS tiempo_ms,
       compilation_time, execution_time, queued_overload_time, bytes_scanned
FROM TABLE(CAFE_ANDINO.INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT => 500))
WHERE execution_status = 'success'
  AND ((query_tag IN ('CAFE_ANDINO_P5_CACHE', 'CAFE_ANDINO_P5_TAMANO', 'CAFE_ANDINO_P5_CLUSTER')
        AND query_type = 'SELECT'
        AND UPPER(query_text) LIKE '%FROM CAFE_ANDINO.ANALYTICS.VENTAS_HISTORICO%')
       OR (query_tag = 'CAFE_ANDINO_P5_GENERADOR'
           AND UPPER(query_text) LIKE '%CREATE TABLE IF NOT EXISTS ANALYTICS.VENTAS_HISTORICO%'))
ORDER BY total_elapsed_time DESC, query_id
LIMIT 3;

-- V6.1: auditoría administrativa y roles de la sesión.
USE ROLE SECURITYADMIN;
USE SECONDARY ROLES NONE;
SHOW ROLES LIKE 'R_%';
SHOW GRANTS TO ROLE SYSADMIN;
SHOW GRANTS OF ROLE R_INGENIERIA;
SHOW GRANTS OF ROLE R_ANALISIS;
SHOW GRANTS OF ROLE R_GERENCIA;
SHOW GRANTS TO ROLE R_INGENIERIA;
SHOW GRANTS TO ROLE R_ANALISIS;
SHOW GRANTS TO ROLE R_GERENCIA;
SHOW GRANTS TO ROLE PUBLIC;
SHOW FUTURE GRANTS TO ROLE R_INGENIERIA;
SHOW FUTURE GRANTS TO ROLE R_ANALISIS;
SHOW FUTURE GRANTS TO ROLE R_GERENCIA;
SHOW FUTURE GRANTS IN SCHEMA CAFE_ANDINO.STAGING;

-- V6.2: Enterprise. Comprobar asociaciones antes y después de los cambios.
USE ROLE SYSADMIN;
USE SECONDARY ROLES NONE;
USE WAREHOUSE WH_CARGA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA STAGING;

SHOW MASKING POLICIES IN SCHEMA STAGING;
SHOW ROW ACCESS POLICIES IN SCHEMA STAGING;
SELECT * FROM TABLE(INFORMATION_SCHEMA.POLICY_REFERENCES(
    REF_ENTITY_NAME => 'CAFE_ANDINO.STAGING.CLIENTES', REF_ENTITY_DOMAIN => 'TABLE'
));
SELECT * FROM TABLE(INFORMATION_SCHEMA.POLICY_REFERENCES(
    REF_ENTITY_NAME => 'CAFE_ANDINO.STAGING.PEDIDOS_DETALLE', REF_ENTITY_DOMAIN => 'TABLE'
));

-- V6.3A: contexto de ingeniería. I1 permite lectura de ANALYTICS.
USE ROLE R_INGENIERIA;
USE SECONDARY ROLES NONE;
USE WAREHOUSE WH_CARGA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA STAGING;
SELECT CURRENT_ROLE(), CURRENT_SECONDARY_ROLES();
SELECT COUNT(*) FROM ANALYTICS.RESUMEN_DIARIO; -- I1

-- I4: ejecutar individualmente. Sin uso de almacén de consultas.
USE WAREHOUSE WH_CONSULTA;

-- V6.3B: contexto y pruebas permitidas de análisis en Enterprise.
USE ROLE R_ANALISIS;
USE SECONDARY ROLES NONE;
USE WAREHOUSE WH_CONSULTA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA STAGING;
SELECT CURRENT_ROLE(), CURRENT_SECONDARY_ROLES();
SELECT id_cliente, ciudad, correo FROM STAGING.CLIENTES ORDER BY id_cliente; -- A1
SELECT DISTINCT ciudad FROM STAGING.PEDIDOS_DETALLE; -- A2
SELECT COUNT(*) FROM ANALYTICS.RESUMEN_DIARIO; -- A3

-- V6.3B-ESTANDAR: sustituye las tres lecturas de V6.3B.
USE ROLE R_ANALISIS;
USE SECONDARY ROLES NONE;
USE WAREHOUSE WH_CONSULTA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA STAGING;
SELECT CURRENT_ROLE(), CURRENT_SECONDARY_ROLES();
SELECT id_cliente, ciudad, correo FROM STAGING.V_CLIENTES_ANALISIS ORDER BY id_cliente; -- A1
SELECT DISTINCT ciudad FROM STAGING.V_PEDIDOS_DETALLE_ANALISIS; -- A2
SELECT COUNT(*) FROM ANALYTICS.RESUMEN_DIARIO; -- A3

-- A4 y A5: usar el contexto de análisis. Ejecutar de una en una, se esperan errores.
SELECT COUNT(*) FROM CAFE_ANDINO.RAW.CLIENTES;
SELECT COUNT(*) FROM CAFE_ANDINO.RAW.VENTAS;

-- V6.3C: contexto y acciones permitidas de gerencia.
USE ROLE R_GERENCIA;
USE SECONDARY ROLES NONE;
USE WAREHOUSE WH_CONSULTA; -- G1
USE DATABASE CAFE_ANDINO;
USE SCHEMA ANALYTICS;
SELECT CURRENT_ROLE(), CURRENT_SECONDARY_ROLES();
SELECT COUNT(*) FROM ANALYTICS.RESUMEN_DIARIO; -- G2
SELECT COUNT(*) FROM ANALYTICS.VENTAS_HISTORICO; -- G3

-- G4 y G5: usar el contexto de gerencia. Ejecutar de una en una, se esperan errores.
SELECT COUNT(*) FROM CAFE_ANDINO.STAGING.CLIENTES;
SELECT COUNT(*) FROM CAFE_ANDINO.RAW.CLIENTES;

-- V6.4: simulación controlada bajo SYSADMIN con permiso APPLY sobre la política.
-- Ejecutar tras 6.4B y antes de 6.5A. Esperado: todas las filas con asteriscos.
USE ROLE SYSADMIN;
USE SECONDARY ROLES NONE;
USE WAREHOUSE WH_CARGA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA STAGING;

EXECUTE USING POLICY_CONTEXT(CURRENT_ROLE => 'R_GERENCIA')
AS SELECT COUNT(*) AS filas, COUNT_IF(correo = '********') AS filas_ocultas
FROM STAGING.CLIENTES;

-- V6.5: pruebas complementarias fuera de las 18 acciones de acceso.
-- Ejecutar esta consulta como R_INGENIERIA: ver todas las ciudades y correos completos.
USE ROLE R_INGENIERIA;
USE SECONDARY ROLES NONE;
USE WAREHOUSE WH_CARGA;
SELECT id_cliente, ciudad, correo FROM CAFE_ANDINO.STAGING.CLIENTES ORDER BY id_cliente;
SELECT DISTINCT ciudad FROM CAFE_ANDINO.STAGING.PEDIDOS_DETALLE ORDER BY ciudad;
