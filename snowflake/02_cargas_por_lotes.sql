-- PARTE 2: CARGAS POR LOTES
-- Paso 2.2: Creacion de tablas RAW

USE ROLE SYSADMIN;
USE WAREHOUSE WH_CARGA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

-- Crear tabla de ventas

CREATE TABLE IF NOT EXISTS RAW.VENTAS (
    id_venta INT,
    fecha DATE,
    tienda VARCHAR(50),
    producto VARCHAR(100),
    cantidad INT,
    precio_unit NUMBER(10, 2),
    archivo_origen VARCHAR(255),
    fecha_carga TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

-- Crear tabla de clientes

CREATE TABLE IF NOT EXISTS RAW.CLIENTES (
    id_cliente INT,
    nombre VARCHAR(100),
    correo VARCHAR(150),
    ciudad VARCHAR(50),
    nivel VARCHAR(50),
    archivo_origen VARCHAR(255),
    fecha_carga TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

-- Verificar estructura de las tablas
SHOW TABLES IN SCHEMA CAFE_ANDINO.RAW;
DESCRIBE TABLE RAW.VENTAS;
DESCRIBE TABLE RAW.CLIENTES;

-- Paso 2.3: Creacion del FILE FORMAT

USE ROLE SYSADMIN;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

CREATE FILE FORMAT IF NOT EXISTS FF_CSV
    TYPE = CSV
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    TRIM_SPACE = TRUE
    EMPTY_FIELD_AS_NULL = TRUE
    ENCODING = 'UTF8'
    --Permite detectar diferencias entre la cantidad de campos del archivo y las columnas esperadas durante una carga directa.
    ERROR_ON_COLUMN_COUNT_MISMATCH = TRUE;

-- Verificacion del FILE FORMAT

SHOW FILE FORMATS IN SCHEMA CAFE_ANDINO.RAW;
DESCRIBE FILE FORMAT FF_CSV;

-- Paso 2.4: Creacion de stages internos

USE ROLE SYSADMIN;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

-- Stage para archivos de ventas

CREATE STAGE IF NOT EXISTS STG_VENTAS
    FILE_FORMAT = (FORMAT_NAME = 'CAFE_ANDINO.RAW.FF_CSV');

-- Stage para archivos de clientes

CREATE STAGE IF NOT EXISTS STG_CLIENTES
    FILE_FORMAT = (FORMAT_NAME = 'CAFE_ANDINO.RAW.FF_CSV');

-- Verificar los stages

SHOW STAGES IN SCHEMA CAFE_ANDINO.RAW;

DESCRIBE STAGE STG_VENTAS;

DESCRIBE STAGE STG_CLIENTES;

-- Listar archivos almacenados

LIST @STG_VENTAS;
LIST @STG_CLIENTES;

-- Paso 2.5: Validacion de ventas_1.csv

USE ROLE SYSADMIN;
USE WAREHOUSE WH_CARGA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

-- Crear tabla temporal de validacion

CREATE TEMPORARY TABLE IF NOT EXISTS RAW.TMP_VENTAS_VALIDACION (
    id_venta INT,
    fecha DATE,
    tienda VARCHAR(50),
    producto VARCHAR(100),
    cantidad INT,
    precio_unit NUMBER(10, 2)
);

-- Validar el archivo sin cargar datos

COPY INTO RAW.TMP_VENTAS_VALIDACION
FROM @CAFE_ANDINO.RAW.STG_VENTAS
FILES = ('ventas_1.csv')
FILE_FORMAT = (FORMAT_NAME = 'CAFE_ANDINO.RAW.FF_CSV')
VALIDATION_MODE = RETURN_ERRORS;

-- Verificar que las tablas continuan vacias

SELECT COUNT(*) AS total_registros
FROM RAW.VENTAS;

SELECT COUNT(*) AS total_registros
FROM RAW.TMP_VENTAS_VALIDACION;

-- Paso 2.6: Carga de registros validos de ventas_1.csv

USE ROLE SYSADMIN;
USE WAREHOUSE WH_CARGA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

COPY INTO RAW.VENTAS (
    id_venta,
    fecha,
    tienda,
    producto,
    cantidad,
    precio_unit,
    archivo_origen,
    fecha_carga
)
FROM (
    SELECT
        $1,
        $2,
        $3,
        $4,
        $5,
        $6,
        METADATA$FILENAME,
        METADATA$START_SCAN_TIME
    FROM @CAFE_ANDINO.RAW.STG_VENTAS
)
FILES = ('ventas_1.csv')
FILE_FORMAT = (FORMAT_NAME = 'CAFE_ANDINO.RAW.FF_CSV')
ON_ERROR = CONTINUE;

--visualizar todas las ventas 
SELECT *
FROM RAW.VENTAS
ORDER BY id_venta;

-- Paso 2.7: Carga de ventas_2.csv sin duplicados

USE ROLE SYSADMIN;
USE WAREHOUSE WH_CARGA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

MERGE INTO RAW.VENTAS AS target
USING (
    SELECT
        CAST($1 AS INT) AS id_venta,
        COALESCE(
            TRY_TO_DATE($2, 'YYYY-MM-DD'),
            TRY_TO_DATE($2, 'DD/MM/YYYY')
        ) AS fecha,
        CAST($3 AS VARCHAR(50)) AS tienda,
        CAST($4 AS VARCHAR(100)) AS producto,
        CAST($5 AS INT) AS cantidad,
        CAST($6 AS NUMBER(10,2)) AS precio_unit,
        METADATA$FILENAME AS archivo_origen,
        METADATA$START_SCAN_TIME::TIMESTAMP_NTZ AS fecha_carga
    FROM @STG_VENTAS/ventas_2.csv
    (FILE_FORMAT => 'CAFE_ANDINO.RAW.FF_CSV')
) AS source

ON target.id_venta = source.id_venta

WHEN NOT MATCHED THEN
    INSERT (
        id_venta,
        fecha,
        tienda,
        producto,
        cantidad,
        precio_unit,
        archivo_origen,
        fecha_carga
    )
    VALUES (
        source.id_venta,
        source.fecha,
        source.tienda,
        source.producto,
        source.cantidad,
        source.precio_unit,
        source.archivo_origen,
        source.fecha_carga
    );