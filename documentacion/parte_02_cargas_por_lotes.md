# Parte 2. Cargas por lotes

La bitácora registra siete filas aceptadas de `ventas_1.csv`. Su venta 7 tiene la palabra `dos` en un campo numérico. Una tabla temporal de seis campos es el destino de la validación nativa, pues el COPY con transformación de metadatos no permite `VALIDATION_MODE`. La carga parcial usa `ON_ERROR = CONTINUE`. [Validación y COPY](https://docs.snowflake.com/en/sql-reference/sql/copy-into-table)

El MERGE de `ventas_2.csv` interpreta ISO y día/mes/año. Inserta los IDs que faltan, entre ellos el 7 recuperado. El ID 8 conserva su valor previo y sus metadatos. Para `ventas_3.csv`, el precio se recupera del histórico si todas las filas del producto tienen un único precio positivo. Primero se comprueba la correspondencia y luego se inserta. Reejecutar el MERGE debe preservar metadatos y conteos.

La carga de clientes usa `ABORT_STATEMENT` y añade el archivo de origen y la hora de ingesta. Se esperan 15 ventas únicas y 5 clientes únicos, con trazabilidad completa. Para el cierre revisa V2.6, V2.8 y V2.10 según la [guía](guia_ejecucion_snowflake.md).

**Estado** — SQL IMPLEMENTADO_LOCALMENTE. Cierre de ventas y clientes PENDIENTE_VERIFICACION. Guarda el resultado de los conteos y el Query ID de la última carga efectiva.
