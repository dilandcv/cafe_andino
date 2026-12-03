-- 5.1: generar una sola vez cinco millones de filas. Puede consumir créditos.
-- Los ID son consecutivos. La fecha recorre el rango completo en cada ciclo.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CARGA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA ANALYTICS;
ALTER SESSION SET QUERY_TAG = 'CAFE_ANDINO_P5_GENERADOR';

CREATE TABLE IF NOT EXISTS ANALYTICS.VENTAS_HISTORICO AS
WITH ids AS (
    SELECT ROW_NUMBER() OVER (ORDER BY SEQ4()) AS id_venta
    FROM TABLE(GENERATOR(ROWCOUNT => 5000000))
),
rango AS (
    SELECT DATE '2025-01-01' AS inicio,
           DATEDIFF(day, DATE '2025-01-01', DATE '2026-11-30') + 1 AS dias
),
ciclos AS (
    SELECT id_venta,
           DATEADD(day, MOD(id_venta - 1, dias), inicio) AS fecha,
           FLOOR((id_venta - 1) / dias) AS ciclo
    FROM ids CROSS JOIN rango
),
atributos AS (
    SELECT id_venta, fecha, MOD(ciclo, 3) AS indice_tienda,
           MOD(FLOOR(ciclo / 3), 3) AS indice_producto,
           MOD(FLOOR(ciclo / 9), 10) + 1 AS cantidad
    FROM ciclos
)
SELECT id_venta, fecha,
       DECODE(indice_tienda, 0, 'Bogotá', 1, 'Medellín', 'Cali') AS tienda,
       DECODE(indice_producto, 0, 'Café americano', 1, 'Capuchino', 'Croissant') AS producto,
       cantidad,
       DECODE(indice_producto, 0, 6500, 1, 9000, 8000) AS precio_unit
FROM atributos
ORDER BY id_venta;

ALTER SESSION UNSET QUERY_TAG;

-- 5.2A: ejecutar en una sola hoja/sesión. Para primera y segunda ejecución, TRUE.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CONSULTA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA ANALYTICS;

ALTER SESSION SET QUERY_TAG = 'CAFE_ANDINO_P5_CACHE';
ALTER SESSION SET USE_CACHED_RESULT = TRUE;

-- 5.2B: la consulta mensual idéntica está en verificaciones.sql, bloque V5.2.
-- Ejecutarla dos veces inmediatamente y registrar los dos Query ID.

-- 5.2C: ejecutar antes del escenario 3, y mantener FALSE en las comparaciones.
ALTER SESSION SET USE_CACHED_RESULT = FALSE;

-- 5.2D: aprobación humana. Si ya estaba suspendido, ejecutar solo RESUME.
-- Ejecutar V5.2 inmediatamente después para medir con caché local frío.
ALTER WAREHOUSE WH_CONSULTA SUSPEND;
ALTER WAREHOUSE WH_CONSULTA RESUME IF SUSPENDED;

-- 5.3A: comparación con resultados en caché deshabilitados. Punto de partida XSMALL.
-- Cada cambio requiere aprobación. Mantener el mismo protocolo de caché local.
ALTER SESSION SET QUERY_TAG = 'CAFE_ANDINO_P5_TAMANO';
ALTER SESSION SET USE_CACHED_RESULT = FALSE;
ALTER WAREHOUSE WH_CONSULTA SET WAREHOUSE_SIZE = 'XSMALL';

-- 5.3B: ejecutar tras medir V5.2 en XSMALL. Luego repetir V5.2 con SMALL.
ALTER WAREHOUSE WH_CONSULTA SET WAREHOUSE_SIZE = 'SMALL';

-- 5.3C: restaurar XSMALL tras capturar la medición de SMALL.
ALTER WAREHOUSE WH_CONSULTA SET WAREHOUSE_SIZE = 'XSMALL';

-- 5.4A: etiquetar la consulta de noviembre y ejecutar V5.4 como línea base.
ALTER SESSION SET QUERY_TAG = 'CAFE_ANDINO_P5_CLUSTER';
ALTER SESSION SET USE_CACHED_RESULT = FALSE;

-- 5.4B: solo tras guardar la línea base y obtener aprobación.
-- El reclustering es asíncrono y puede consumir créditos de cómputo y almacenamiento.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CONSULTA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA ANALYTICS;

ALTER TABLE ANALYTICS.VENTAS_HISTORICO CLUSTER BY (fecha);

-- 5.4C: suspensión opcional y aprobada del reclustering al acabar la comparación.
ALTER TABLE ANALYTICS.VENTAS_HISTORICO SUSPEND RECLUSTER;

-- 5.5A: al terminar las mediciones, restaurar los parámetros por defecto de la sesión.
ALTER SESSION UNSET USE_CACHED_RESULT, QUERY_TAG;

-- 5.5B: suspensión de cómputo. Ejecutar cada sentencia solo si sigue activo.
-- La tarea y la tabla dinámica deben estar suspendidas antes de estos bloques.
USE ROLE SYSADMIN;
ALTER WAREHOUSE WH_CARGA SUSPEND;

-- 5.5C: suspensión independiente del warehouse de consultas.
USE ROLE SYSADMIN;
ALTER WAREHOUSE WH_CONSULTA SUSPEND;
