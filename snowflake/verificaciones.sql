-- ==========================================
-- PARTE 1: VERIFICACION DEL ENTORNO
-- ==========================================

USE ROLE SYSADMIN;
USE DATABASE CAFE_ANDINO;

SHOW DATABASES LIKE 'CAFE_ANDINO';

SHOW SCHEMAS IN DATABASE CAFE_ANDINO;

SHOW WAREHOUSES LIKE 'WH_%';


-- ==========================================
-- PARTE 2: VERIFICACION DE CARGAS POR LOTES
-- ==========================================

USE WAREHOUSE WH_CARGA;
USE SCHEMA RAW;

-- Verificar tablas
SHOW TABLES IN SCHEMA RAW;

DESCRIBE TABLE RAW.VENTAS;
DESCRIBE TABLE RAW.CLIENTES;

-- Verificar file format
DESCRIBE FILE FORMAT FF_CSV;

-- Verificar stages
SHOW STAGES IN SCHEMA RAW;

LIST @STG_VENTAS;
LIST @STG_CLIENTES;

-- Paso 2.6: Verificar carga de ventas_1.csv
SELECT COUNT(*) AS total_registros
FROM RAW.VENTAS;

SELECT *
FROM RAW.VENTAS
ORDER BY id_venta;

SELECT COUNT(*) AS registros_sin_metadatos
FROM RAW.VENTAS
WHERE archivo_origen IS NULL
   OR fecha_carga IS NULL;


-- Paso 2.7: Validacion previa de ventas_2.csv

USE ROLE SYSADMIN;
USE WAREHOUSE WH_CONSULTA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

SELECT
    $1 AS id_venta,
    $2 AS fecha_original,
    COALESCE(
        TRY_TO_DATE($2, 'YYYY-MM-DD'),
        TRY_TO_DATE($2, 'DD/MM/YYYY')
    ) AS fecha_convertida
FROM @STG_VENTAS/ventas_2.csv
(FILE_FORMAT => 'CAFE_ANDINO.RAW.FF_CSV');

SELECT
    COUNT(*) AS total_ventas,
    COUNT(DISTINCT id_venta) AS ventas_unicas
FROM RAW.VENTAS;

