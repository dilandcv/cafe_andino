# Estructura de Snowflake - Cafe Andino

## Base de datos

CAFE_ANDINO

## Esquemas

- RAW
- STAGING
- ANALYTICS

## Warehouses

- WH_CARGA: cargas y transformaciones.
- WH_CONSULTA: consultas y reportes.

## Tabla CAFE_ANDINO.RAW.VENTAS

| Columna | Tipo de dato |
|---|---|
| id_venta | INT |
| fecha | DATE |
| tienda | VARCHAR(50) |
| producto | VARCHAR(100) |
| cantidad | INT |
| precio_unit | NUMBER(10,2) |
| archivo_origen | VARCHAR(255) |
| fecha_carga | TIMESTAMP_NTZ |

## Tabla CAFE_ANDINO.RAW.CLIENTES

| Columna | Tipo de dato |
|---|---|
| id_cliente | INT |
| nombre | VARCHAR(100) |
| correo | VARCHAR(150) |
| ciudad | VARCHAR(50) |
| nivel | VARCHAR(50) |
| archivo_origen | VARCHAR(255) |
| fecha_carga | TIMESTAMP_NTZ |

## File formats

- CAFE_ANDINO.RAW.FF_CSV

## Stages internos

- CAFE_ANDINO.RAW.STG_VENTAS
- CAFE_ANDINO.RAW.STG_CLIENTES

## Reglas

- Respetar los nombres y tipos de datos documentados.
- No inventar columnas ni tablas.
- No asumir la existencia de objetos no documentados.
- Solicitar aclaracion cuando falte informacion.

## Objetos implementados localmente y pendientes de verificar en la cuenta

### RAW.PEDIDOS

| Columna | Tipo |
| --- | --- |
| documento | VARIANT |
| archivo_origen | VARCHAR(255) |
| fecha_carga | TIMESTAMP_LTZ |
| fila_archivo | NUMBER(38,0) |

- Formato: RAW.FF_JSON.
- Stages internos: RAW.STG_PEDIDOS y RAW.STG_PEDIDOS_CONTINUO.
- Pipe: RAW.PIPE_PEDIDOS. Stream de inserciones: RAW.STR_PEDIDOS.

### STAGING.PEDIDOS_DETALLE

| Columna | Tipo |
| --- | --- |
| pedido_id, id_cliente | NUMBER(38,0) |
| fecha | DATE |
| ciudad | VARCHAR(50) |
| producto | VARCHAR(100) |
| cantidad | NUMBER(12,0) |
| precio | NUMBER(12,2) |
| total_linea | NUMBER(24,2) |

STAGING.PEDIDOS_SIN_ITEMS tiene pedido_id, fecha e id_cliente con los mismos
tipos. STAGING.PROCESAR_PEDIDOS(VARCHAR) transforma el lote inicial o el stream.
STAGING.TASK_PEDIDOS_DETALLE usa WH_CARGA y procesa las inserciones.

### ANALYTICS.RESUMEN_DIARIO

Tabla dinámica con fecha DATE, ciudad VARCHAR(50), producto VARCHAR(100),
unidades NUMBER(38,0) e ingresos NUMBER(38,2).

### ANALYTICS.VENTAS_HISTORICO

Tabla sintética con id_venta NUMBER, fecha DATE, tienda VARCHAR, producto
VARCHAR, cantidad NUMBER y precio_unit NUMBER.

### STAGING.CLIENTES y controles de acceso

- La tabla conserva id_cliente INT, nombre VARCHAR(100), correo VARCHAR(150),
  ciudad VARCHAR(50) y nivel VARCHAR(50) de RAW.CLIENTES.
- Enterprise o superior: STAGING.MP_CORREO protege correo. STAGING.RAP_CIUDAD
  protege las filas de clientes y pedidos de detalle.
- Alternativa Standard: STAGING.V_CLIENTES_ANALISIS y
  STAGING.V_PEDIDOS_DETALLE_ANALISIS exponen las mismas columnas con las
  restricciones de R_ANALISIS.
- Roles: R_INGENIERIA usa WH_CARGA, lee y escribe RAW y STAGING y lee ANALYTICS.
  R_ANALISIS usa WH_CONSULTA, lee la publicación de STAGING y ANALYTICS.
  R_GERENCIA usa WH_CONSULTA y lee ANALYTICS.
