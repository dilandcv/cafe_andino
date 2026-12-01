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