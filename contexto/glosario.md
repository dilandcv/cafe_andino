# Glosario técnico

## Snowflake

Plataforma de datos en la nube que permite almacenar,
procesar y consultar información.

## Database

Contenedor lógico que agrupa esquemas y otros objetos.

## Schema

Espacio que organiza tablas, vistas y otros objetos.

## Warehouse

Recursos de cómputo utilizados para ejecutar consultas
y procesar datos.

## RAW

Capa donde se almacenan los datos de origen.

## STAGING

Capa donde se limpian y transforman los datos.

## ANALYTICS

Capa destinada a consultas, análisis y reportes.

## Stage

Ubicación utilizada para almacenar archivos que serán
cargados o procesados por Snowflake.

## File Format

Configuración que indica cómo interpretar un archivo.

## COPY INTO

Comando utilizado, entre otros usos, para cargar datos
desde archivos hacia una tabla.

## VARIANT

Tipo de dato que permite almacenar información
semiestructurada, como documentos JSON.

## FLATTEN

Función que permite convertir estructuras anidadas,
como arreglos JSON, en filas.

## Snowpipe

Servicio de Snowflake para la ingesta continua de datos.

## Stream

Objeto que permite identificar cambios en los datos
de una tabla desde un punto de seguimiento.

## Task

Objeto que permite ejecutar operaciones SQL de manera
programada o mediante condiciones.

## Dynamic Table

Tabla cuyo contenido se actualiza automáticamente
según una consulta y una configuración de actualización.

## MERGE

Comando que permite insertar, actualizar o eliminar
registros según condiciones de coincidencia.

## RBAC

Control de acceso basado en roles.

## Masking Policy

Política que controla cómo se muestran los valores
de una columna según las condiciones de acceso.

## Row Access Policy

Política que controla qué filas puede consultar
un usuario según las condiciones establecidas.


## Offset del stream

Punto desde el cual Snowflake identifica cambios. Una consulta de lectura no
lo mueve. Una transacción de escritura que usa el stream lo avanza al confirmar.

## Caché de resultados y caché del warehouse

Snowflake puede volver a entregar un resultado persistido compatible. Un
warehouse activo también puede servir parte de los datos escaneados desde su
disco local. La suspensión descarta este segundo caché.

## Micropartición y clustering

Snowflake almacena datos en microparticiones. Un filtro puede omitir grupos
incompatibles con sus rangos. Una clave de clustering organiza esos rangos
y puede tener un costo de mantenimiento.

## Query ID y Query Profile

El ID identifica una ejecución concreta. Query Profile muestra operadores y
métricas como las particiones escaneadas y el trabajo de cada operador.

## Vista segura

Vista que restringe la exposición de su definición y puede publicar
columnas y filas seleccionadas sin otorgar acceso directo a la tabla base.
