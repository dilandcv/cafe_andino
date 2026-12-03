# Parte 6. Seguridad y control de acceso

`SECURITYADMIN` gestiona roles y accesos. Los tres roles se conceden a `SYSADMIN`. Ingeniería recibe permiso de lectura y escritura en RAW y STAGING, con `WH_CARGA`. Análisis consulta STAGING y ANALYTICS con `WH_CONSULTA`. Gerencia consulta ANALYTICS con `WH_CONSULTA`. Las tablas, vistas y tablas dinámicas de ANALYTICS se conceden como objetos actuales y futuros. Las políticas se gestionan por personas autorizadas.

## Enterprise o superior

En `STAGING.CLIENTES`, ingeniería ve el correo completo y análisis ve el dominio. La rama de gerencia devuelve asteriscos. V6.4 usa `POLICY_CONTEXT` para simular el rol como propietario autorizado, después de anexar la máscara y antes de vincular la política de filas. El simulador requiere OWNERSHIP sobre la tabla y APPLY sobre la política. Si la verificación se hace después de aplicar la política de filas, el resultado vacío para gerencia es coherente con su alcance. Conserva la evidencia de la simulación inicial y la denegación G4. [Política de enmascaramiento](https://docs.snowflake.com/en/sql-reference/sql/create-masking-policy) · [Simulación de políticas](https://docs.snowflake.com/en/sql-reference/functions/policy_context)

La política de filas sobre clientes y detalle permite todas las ciudades a ingeniería y solo Bogotá a análisis. SYSADMIN mantiene visibilidad para transformar, verificar y refrescar el resumen. El lugar de residencia o trabajo del analista no es una condición de esta política. Crea vacías las nuevas tablas sensibles y aplica el control antes de cargar datos. Incluye el filtro al crear una vista que lea datos sensibles. [Políticas de filas](https://docs.snowflake.com/en/sql-reference/sql/create-row-access-policy)

## Alternativa para Standard

Publica las dos vistas seguras de 6.6A y concede su lectura con 6.6B. Las vistas conservan las columnas autorizadas y el filtro de Bogotá. Ingeniería usa las tablas base y gerencia solo ANALYTICS. Conserva el SELECT de análisis sobre la tabla no sensible de pedidos vacíos. Revisa y autoriza los grants de nuevas vistas seguras individualmente, para que una tabla futura recién creada no exponga datos. La rama de máscara de gerencia se comprueba con su denegación de acceso en Standard. [Vistas seguras](https://docs.snowflake.com/en/user-guide/views-secure)

## Dieciocho pruebas de acceso

Ejecuta cada caso denegado individualmente. Activa un solo rol primario y usa `USE SECONDARY ROLES NONE`. Audita `PUBLIC`, herencias y grants directos antes de interpretar un resultado. Los DML tienen un filtro siempre falso. I2 e I3 se hacen en transacciones que terminan con ROLLBACK.

| ID | Rol | Acción | Esperado | Resultado real / Query ID |
| --- | --- | --- | --- | --- |
| I1 | R_INGENIERIA | Leer RESUMEN_DIARIO | Permitida | |
| I2 | R_INGENIERIA | UPDATE de prueba en RAW.VENTAS | Permitida, cero filas | |
| I3 | R_INGENIERIA | UPDATE de prueba en STAGING.CLIENTES | Permitida, cero filas | |
| I4 | R_INGENIERIA | Activar WH_CONSULTA | Denegada | |
| I5 | R_INGENIERIA | UPDATE de prueba en VENTAS_HISTORICO | Denegada | |
| I6 | R_INGENIERIA | INSERT de prueba en VENTAS_HISTORICO | Denegada | |
| A1 | R_ANALISIS | Leer clientes de STAGING por la publicación de su edición | Permitida, Bogotá y correo con dominio | |
| A2 | R_ANALISIS | Leer detalle de STAGING por la publicación de su edición | Permitida, Bogotá | |
| A3 | R_ANALISIS | Leer RESUMEN_DIARIO | Permitida | |
| A4 | R_ANALISIS | Leer RAW.CLIENTES | Denegada | |
| A5 | R_ANALISIS | Leer RAW.VENTAS | Denegada | |
| A6 | R_ANALISIS | UPDATE de prueba en PEDIDOS_SIN_ITEMS | Denegada | |
| G1 | R_GERENCIA | Activar WH_CONSULTA | Permitida | |
| G2 | R_GERENCIA | Leer RESUMEN_DIARIO | Permitida | |
| G3 | R_GERENCIA | Leer VENTAS_HISTORICO | Permitida | |
| G4 | R_GERENCIA | Leer STAGING.CLIENTES | Denegada | |
| G5 | R_GERENCIA | Leer RAW.CLIENTES | Denegada | |
| G6 | R_GERENCIA | UPDATE de prueba en VENTAS_HISTORICO | Denegada | |

**Estado** — IMPLEMENTADO_LOCALMENTE. Edición, permisos efectivos, políticas y 18 resultados PENDIENTE_VERIFICACION.
