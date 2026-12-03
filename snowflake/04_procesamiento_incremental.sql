-- 4.1: stream de inserciones. SHOW_INITIAL_ROWS incluye los pedidos ya presentes.
-- Esperado si se siguió la guía: el primer consumo incluye 101 a 106.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CARGA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

CREATE STREAM IF NOT EXISTS RAW.STR_PEDIDOS ON TABLE RAW.PEDIDOS
    APPEND_ONLY = TRUE
    SHOW_INITIAL_ROWS = TRUE;

-- 4.1B: arranque desde las filas iniciales, con la tarea aún sin crear o suspendida.
-- Ejecutar solo si V4.1 muestra filas del stream. Tras el CALL, verificar 105 y 106.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CARGA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA STAGING;

CALL STAGING.PROCESAR_PEDIDOS('INCREMENTAL');

-- 4.2A: crear la tarea suspendida. Ejecuta el mismo procedimiento que 3.3B.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CARGA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA STAGING;

CREATE TASK IF NOT EXISTS STAGING.TASK_PEDIDOS_DETALLE
    WAREHOUSE = WH_CARGA
    SCHEDULE = '5 MINUTES'
    WHEN SYSTEM$STREAM_HAS_DATA('CAFE_ANDINO.RAW.STR_PEDIDOS')
AS
    CALL CAFE_ANDINO.STAGING.PROCESAR_PEDIDOS('INCREMENTAL');

-- 4.2B: solo una persona autorizada, si no existe este permiso de cuenta.
-- Un rol con MANAGE GRANTS puede concederlo. El dueño de la tarea es SYSADMIN.
USE ROLE SECURITYADMIN;
GRANT EXECUTE TASK ON ACCOUNT TO ROLE SYSADMIN;

-- 4.2C: reanudar solo después de confirmar que 4.1B procesó 105 y 106.
-- Esperado antes de pedidos_3: ocho líneas de detalle y un pedido vacío.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CARGA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA STAGING;

ALTER TASK STAGING.TASK_PEDIDOS_DETALLE RESUME;

-- 4.3: objetivo de cinco minutos desde STAGING, acorde con la tarea.
-- Snowflake puede tardar más según carga y capacidad, y la ingesta añade tiempo.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CARGA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA ANALYTICS;

CREATE DYNAMIC TABLE IF NOT EXISTS ANALYTICS.RESUMEN_DIARIO
    TARGET_LAG = '5 minutes'
    WAREHOUSE = WH_CARGA
    REFRESH_MODE = INCREMENTAL
    INITIALIZE = ON_CREATE
AS
SELECT fecha, ciudad, producto, SUM(cantidad) AS unidades, SUM(total_linea) AS ingresos
FROM CAFE_ANDINO.STAGING.PEDIDOS_DETALLE
GROUP BY fecha, ciudad, producto;

-- 4.3B: reanudar una tabla dinámica existente si está suspendida y hay aprobación.
USE ROLE SYSADMIN;
USE DATABASE CAFE_ANDINO;
USE SCHEMA ANALYTICS;

ALTER DYNAMIC TABLE ANALYTICS.RESUMEN_DIARIO RESUME;

-- 4.4: subir pedidos_3.json a RAW.STG_PEDIDOS_CONTINUO.
-- Ejecutar REFRESH solo en la variante manual. Esperar a pipe, tarea y tabla dinámica.
-- Esperado al finalizar: ocho documentos, nueve líneas vigentes y un pedido vacío.
USE ROLE SYSADMIN;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

ALTER PIPE RAW.PIPE_PEDIDOS REFRESH PREFIX = 'pedidos_3.json';

-- 4.5A: suspender la tarea tras las comprobaciones. Esperar que termine si ya corre.
USE ROLE SYSADMIN;
USE DATABASE CAFE_ANDINO;
USE SCHEMA STAGING;

ALTER TASK STAGING.TASK_PEDIDOS_DETALLE SUSPEND;

-- 4.5B: suspender los refrescos de la tabla dinámica. Conserva su última versión.
USE ROLE SYSADMIN;
USE DATABASE CAFE_ANDINO;
USE SCHEMA ANALYTICS;

ALTER DYNAMIC TABLE ANALYTICS.RESUMEN_DIARIO SUSPEND;
