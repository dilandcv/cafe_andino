Utilizamos WH_CARGA y WH_CONSULTA para aislar las cargas de datos de las consultas y controlar el rendimiento y los costos.
Snowflake cobra el almacenamiento según el volumen promedio de datos almacenados durante el mes.
El cómputo se cobra mediante créditos según el tamaño y el tiempo que permanece activo el warehouse.
La facturación es por segundo, con un mínimo de 60 segundos cada vez que se inicia o reanuda.
## Verificación

La creación y verificación inicial constan en la bitácora. Usa V1 de
`verificaciones.sql` para revisar el estado actual. El archivo
`01_entorno.sql` crea objetos ausentes por bloques con `SYSADMIN`. Comprueba
que los tamaños de los warehouses sean XSMALL, con suspensión de 60 segundos
y reanudación automática.
