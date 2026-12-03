-- 3.1: objetos de ingesta. RAW conserva un documento completo por fila.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CARGA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

CREATE TABLE IF NOT EXISTS RAW.PEDIDOS (
    documento VARIANT NOT NULL,
    archivo_origen VARCHAR(255) NOT NULL,
    fecha_carga TIMESTAMP_LTZ NOT NULL,
    fila_archivo NUMBER(38,0) NOT NULL
);

CREATE FILE FORMAT IF NOT EXISTS RAW.FF_JSON
    TYPE = JSON
    STRIP_OUTER_ARRAY = FALSE
    STRIP_NULL_VALUES = FALSE;

CREATE STAGE IF NOT EXISTS RAW.STG_PEDIDOS
    FILE_FORMAT = (FORMAT_NAME = 'CAFE_ANDINO.RAW.FF_JSON');

CREATE STAGE IF NOT EXISTS RAW.STG_PEDIDOS_CONTINUO
    FILE_FORMAT = (FORMAT_NAME = 'CAFE_ANDINO.RAW.FF_JSON');

-- 3.2: subir pedidos_1.json a STG_PEDIDOS y ejecutar este bloque.
-- Esperado: cuatro documentos y metadatos para cada fila.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CARGA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

COPY INTO RAW.PEDIDOS (documento, archivo_origen, fecha_carga, fila_archivo)
FROM (
    SELECT $1, METADATA$FILENAME, METADATA$START_SCAN_TIME, METADATA$FILE_ROW_NUMBER
    FROM @CAFE_ANDINO.RAW.STG_PEDIDOS
)
FILES = ('pedidos_1.json')
FILE_FORMAT = (FORMAT_NAME = 'CAFE_ANDINO.RAW.FF_JSON')
ON_ERROR = ABORT_STATEMENT;

-- 3.3A: tablas y transformación compartida entre lote inicial y tarea.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CARGA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA STAGING;

CREATE TABLE IF NOT EXISTS STAGING.PEDIDOS_DETALLE (
    pedido_id NUMBER(38,0) NOT NULL,
    fecha DATE NOT NULL,
    id_cliente NUMBER(38,0) NOT NULL,
    ciudad VARCHAR(50),
    producto VARCHAR(100) NOT NULL,
    cantidad NUMBER(12,0) NOT NULL,
    precio NUMBER(12,2) NOT NULL,
    total_linea NUMBER(24,2) NOT NULL
);

CREATE TABLE IF NOT EXISTS STAGING.PEDIDOS_SIN_ITEMS (
    pedido_id NUMBER(38,0) NOT NULL,
    fecha DATE NOT NULL,
    id_cliente NUMBER(38,0) NOT NULL
);

CREATE PROCEDURE IF NOT EXISTS STAGING.PROCESAR_PEDIDOS(modo VARCHAR)
RETURNS VARCHAR
LANGUAGE SQL
EXECUTE AS CALLER
AS
$$
DECLARE
    origen VARCHAR;
    modo_invalido EXCEPTION (-20001, 'Indique LOTE o INCREMENTAL.');
BEGIN
    IF (modo = 'LOTE') THEN
        origen := 'CAFE_ANDINO.RAW.PEDIDOS';
    ELSEIF (modo = 'INCREMENTAL') THEN
        origen := 'CAFE_ANDINO.RAW.STR_PEDIDOS';
    ELSE
        RAISE modo_invalido;
    END IF;

    -- Una sola lectura materializa ambos tipos de salida. Sin esta tabla temporal,
    -- una nueva carga entre sentencias podría producir versiones distintas en las
    -- dos tablas. Se crea antes de la transacción y desaparece al terminar la llamada.
    CREATE PROCEDURE SCOPED TEMP TABLE lote_pedidos (
        pedido_id NUMBER(38,0) NOT NULL,
        fecha DATE NOT NULL,
        id_cliente NUMBER(38,0) NOT NULL,
        ciudad VARCHAR(50),
        producto VARCHAR(100),
        cantidad NUMBER(12,0),
        precio NUMBER(12,2),
        sin_items BOOLEAN NOT NULL
    );

    BEGIN TRANSACTION;
    BEGIN
        INSERT INTO lote_pedidos (
            pedido_id, fecha, id_cliente, ciudad, producto, cantidad, precio, sin_items
        )
        WITH afectados AS (
            SELECT DISTINCT documento:pedido_id::NUMBER(38,0) AS pedido_id
            FROM IDENTIFIER(:origen)
        ),
        primera_copia AS (
            SELECT p.documento, p.archivo_origen, p.fecha_carga, p.fila_archivo,
                   a.pedido_id
            FROM CAFE_ANDINO.RAW.PEDIDOS p
            JOIN afectados a ON a.pedido_id = p.documento:pedido_id::NUMBER(38,0)
            -- Un archivo publicado es inmutable. Una recarga conserva su antigüedad.
            QUALIFY ROW_NUMBER() OVER (
                PARTITION BY p.archivo_origen, p.fila_archivo
                ORDER BY p.fecha_carga
            ) = 1
        ),
        vigentes AS (
            SELECT pedido_id, documento
            FROM primera_copia
            QUALIFY ROW_NUMBER() OVER (
                PARTITION BY pedido_id
                ORDER BY fecha_carga DESC, archivo_origen DESC, fila_archivo DESC
            ) = 1
        ),
        clientes AS (
            SELECT id_cliente, ciudad
            FROM CAFE_ANDINO.RAW.CLIENTES
            QUALIFY ROW_NUMBER() OVER (
                PARTITION BY id_cliente ORDER BY fecha_carga DESC NULLS LAST,
                archivo_origen DESC NULLS LAST, ciudad
            ) = 1
        ),
        pedidos AS (
            SELECT v.pedido_id,
                   TO_DATE(v.documento:fecha::VARCHAR, 'YYYY-MM-DD') AS fecha,
                   v.documento:id_cliente::NUMBER(38,0) AS id_cliente,
                   COALESCE(NULLIF(AS_VARCHAR(v.documento:cliente:ciudad), ''), c.ciudad) AS ciudad,
                   v.documento:items AS items
            FROM vigentes v
            LEFT JOIN clientes c ON c.id_cliente = v.documento:id_cliente::NUMBER(38,0)
        )
        SELECT p.pedido_id, p.fecha, p.id_cliente, p.ciudad,
               f.value:producto::VARCHAR,
               TO_NUMBER(f.value:cantidad::VARCHAR, 12, 0),
               TO_DECIMAL(f.value:precio::VARCHAR, 12, 2),
               ARRAY_SIZE(p.items) = 0
        FROM pedidos p, LATERAL FLATTEN(INPUT => p.items, OUTER => TRUE) f;

        -- Reemplazar el pedido completo, incluso al pasar de productos a vacío o viceversa.
        DELETE FROM CAFE_ANDINO.STAGING.PEDIDOS_DETALLE
        WHERE pedido_id IN (SELECT pedido_id FROM lote_pedidos);

        DELETE FROM CAFE_ANDINO.STAGING.PEDIDOS_SIN_ITEMS
        WHERE pedido_id IN (SELECT pedido_id FROM lote_pedidos);

        INSERT INTO CAFE_ANDINO.STAGING.PEDIDOS_DETALLE (
            pedido_id, fecha, id_cliente, ciudad, producto, cantidad, precio, total_linea
        )
        SELECT pedido_id, fecha, id_cliente, ciudad, producto, cantidad, precio, cantidad * precio
        FROM lote_pedidos
        WHERE NOT sin_items;

        INSERT INTO CAFE_ANDINO.STAGING.PEDIDOS_SIN_ITEMS (pedido_id, fecha, id_cliente)
        SELECT pedido_id, fecha, id_cliente FROM lote_pedidos WHERE sin_items;

        COMMIT;
    EXCEPTION
        WHEN OTHER THEN
            ROLLBACK;
            RAISE;
    END;
    RETURN 'Pedidos procesados.';
END;
$$;

-- 3.3B: procesamiento inicial. Ejecutar solo con la tarea suspendida o aún sin crear.
-- Esperado tras pedidos_1: cinco líneas, el pedido 102 con cantidad 3 y el 104 sin ítems.
USE ROLE SYSADMIN;
USE WAREHOUSE WH_CARGA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA STAGING;

CALL STAGING.PROCESAR_PEDIDOS('LOTE');

-- 3.4A: elegir el modo ANTES de la primera creación. La implementación usa REFRESH.
-- Solo en cuentas AWS con vista previa disponible, cambiar FALSE por TRUE antes
-- de la primera creación habilita eventos del stage interno sin integración externa.
-- IF NOT EXISTS conserva el modo de un pipe existente. Consultarlo antes de continuar.
USE ROLE SYSADMIN;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

CREATE PIPE IF NOT EXISTS RAW.PIPE_PEDIDOS
    AUTO_INGEST = FALSE
AS
COPY INTO CAFE_ANDINO.RAW.PEDIDOS (documento, archivo_origen, fecha_carga, fila_archivo)
FROM (
    SELECT $1, METADATA$FILENAME, METADATA$START_SCAN_TIME, METADATA$FILE_ROW_NUMBER
    FROM @CAFE_ANDINO.RAW.STG_PEDIDOS_CONTINUO
)
FILE_FORMAT = (FORMAT_NAME = 'CAFE_ANDINO.RAW.FF_JSON')
ON_ERROR = SKIP_FILE;

-- 3.4B: variante manual. Subir pedidos_2.json recientemente y encolar.
-- Esperado tras completar la cola: dos documentos nuevos, seis en RAW.
-- Si se eligieron eventos, omitir este bloque y esperar la ingesta automática.
USE ROLE SYSADMIN;
USE DATABASE CAFE_ANDINO;
USE SCHEMA RAW;

ALTER PIPE RAW.PIPE_PEDIDOS REFRESH PREFIX = 'pedidos_2.json';
