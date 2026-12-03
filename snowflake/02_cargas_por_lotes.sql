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

-- Paso 2.5A: destino temporal para la validación nativa del CSV.
-- No conserva datos. La validación 2.5B se ejecuta en la misma hoja y sesión.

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

-- Paso 2.6: carga parcial. Esperado en la primera carga: siete filas y un rechazo.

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

-- Paso 2.7: inserta solo IDs nuevos. Esperado acumulado: doce ventas.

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
    WHERE METADATA$FILENAME = 'ventas_2.csv'
      AND $1 IS NOT NULL
      AND COALESCE(TRY_TO_DATE($2, 'YYYY-MM-DD'),
                   TRY_TO_DATE($2, 'DD/MM/YYYY')) IS NOT NULL
    QUALIFY ROW_NUMBER() OVER (PARTITION BY $1::INT
                               ORDER BY METADATA$FILE_ROW_NUMBER) = 1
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

-- Paso 2.8: carga de ventas_3.csv. Ejecutar primero la comprobación 2.8A.
-- Solo se usa un precio si hay un único valor histórico, positivo y sin nulos.
-- Esperado acumulado: quince ventas, con precios 6500, 8000 y 9000 para 13–15.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CARGA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

MERGE INTO RAW.VENTAS AS destino
USING (
    WITH precios AS (
        SELECT producto, MIN(precio_unit) AS precio_unit
        FROM RAW.VENTAS
        GROUP BY producto
        HAVING COUNT(*) = COUNT(precio_unit)
           AND COUNT(DISTINCT precio_unit) = 1
           AND MIN(precio_unit) > 0
    )
    SELECT
        f.$1::INT AS id_venta,
        TO_DATE(f.$2, 'YYYY-MM-DD') AS fecha,
        f.$3::VARCHAR AS tienda,
        f.$4::VARCHAR AS producto,
        f.$5::INT AS cantidad,
        p.precio_unit,
        f.METADATA$FILENAME AS archivo_origen,
        f.METADATA$START_SCAN_TIME::TIMESTAMP_NTZ AS fecha_carga
    FROM @RAW.STG_VENTAS/ventas_3.csv
        (FILE_FORMAT => 'CAFE_ANDINO.RAW.FF_CSV') f
    JOIN precios p ON p.producto = f.$4
    WHERE f.METADATA$FILENAME = 'ventas_3.csv' AND f.$1 IS NOT NULL
    QUALIFY ROW_NUMBER() OVER (PARTITION BY f.$1::INT
                               ORDER BY f.METADATA$FILE_ROW_NUMBER) = 1
) AS origen
ON destino.id_venta = origen.id_venta
WHEN NOT MATCHED THEN INSERT (
    id_venta, fecha, tienda, producto, cantidad, precio_unit, archivo_origen, fecha_carga
) VALUES (
    origen.id_venta, origen.fecha, origen.tienda, origen.producto, origen.cantidad,
    origen.precio_unit, origen.archivo_origen, origen.fecha_carga
);

-- Paso 2.9: repetir únicamente el MERGE 2.8 como prueba de idempotencia.
-- Esperado: cero inserciones y las mismas filas y metadatos.

-- Paso 2.10: carga de clientes. Esperado: cinco, sin carga parcial.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CARGA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

COPY INTO RAW.CLIENTES (id_cliente, nombre, correo, ciudad, nivel, archivo_origen, fecha_carga)
FROM (
    SELECT $1, $2, $3, $4, $5, METADATA$FILENAME, METADATA$START_SCAN_TIME
    FROM @RAW.STG_CLIENTES
)
FILES = ('clientes.csv')
FILE_FORMAT = (FORMAT_NAME = 'CAFE_ANDINO.RAW.FF_CSV')
ON_ERROR = ABORT_STATEMENT;
