# Registro de decisiones técnicas

## Etapa 0: Configuración del entorno

### DEC-001: Lenguaje de programación

- Decisión: utilizar Python.
- Motivo: facilitar el desarrollo y aprendizaje
  de agentes de inteligencia artificial.
- Estado: aprobada.

### DEC-002: Arquitectura

- Decisión: utilizar cuatro agentes especialistas
  y un agente coordinador.
- Motivo: separar responsabilidades.
- Estado: aprobada.

### DEC-003: Frameworks

- Decisión: utilizar Python sin frameworks
  de orquestación multiagente inicialmente.
- Motivo: comprender la lógica de los agentes.
- Estado: aprobada.

### DEC-004: Modelo de inteligencia artificial

- Decisión: utilizar Gemini 3.5 Flash Lite.
- Motivo: disponibilidad y generación de respuestas
  comprobada mediante su API.
- Incidencias:
  - gemini-flash-latest: error 404.
  - gemini-2.5-flash: error 404.
  - gemini-3.8-flash: error 503.
- Solución: utilizar gemini-3.5-flash-lite.
- Verificación: respuesta exitosa desde Python.
- Estado: aprobada.

### DEC-005: Seguridad

- Decisión: los agentes no ejecutarán SQL ni tendrán
  credenciales de Snowflake.
- Motivo: evitar operaciones no autorizadas.
- Estado: aprobada.

### DEC-006: Entorno de desarrollo

- Decisión: utilizar Windows, PowerShell y Python 3.12.
- Motivo: herramientas disponibles actualmente.
- Estado: aprobada.

### DEC-007: Entorno virtual

- Decisión: ejecutar directamente el intérprete
  de .venv sin activar scripts de PowerShell.
- Motivo: respetar las políticas de seguridad
  del equipo.
- Estado: aprobada.

## Parte 1: Entorno Snowflake

### DEC-009: Arquitectura de datos

- Base de datos: CAFE_ANDINO.
- Esquemas: RAW, STAGING y ANALYTICS.
- Motivo: separar los datos según su propósito.
- Estado: implementada.

### DEC-010: Separación de cómputo

- WH_CARGA: cargas y transformaciones.
- WH_CONSULTA: consultas y reportes.
- Motivo: aislamiento de cargas de trabajo.
- Estado: implementada.

### DEC-011: Control de costos

- WAREHOUSE_SIZE: XSMALL.
- AUTO_SUSPEND: 60 segundos.
- AUTO_RESUME: TRUE.
- INITIALLY_SUSPENDED: TRUE.
- Motivo: evitar consumo innecesario de créditos.
- Estado: implementada.

### DEC-012: Rol administrativo

- Decisión: utilizar SYSADMIN.
- Motivo: evitar el uso rutinario de ACCOUNTADMIN.
- Estado: implementada.

## Resultado de la Parte 1

- Base de datos creada.
- Tres esquemas creados.
- Dos warehouses configurados.
- Objetos verificados por el usuario.
- Código SQL respaldado localmente.
- Agente SQL utilizado durante la implementación.

## Parte 2: Cargas por lotes

### DEC-013: Validacion de archivos

- Validar ventas_1.csv antes de cargarlo.
- Utilizar una tabla temporal de seis columnas.
- Utilizar VALIDATION_MODE = RETURN_ERRORS.
- Conservar los archivos originales sin modificaciones.
- Estado: implementada.

### DEC-014: Tratamiento de registros defectuosos

- Cargar los registros validos de ventas_1.csv.
- Omitir los registros que presenten errores.
- Mantener CANTIDAD como un tipo numerico.
- No convertir automaticamente palabras en numeros.
- Recuperar la venta 7 desde ventas_2.csv.
- Evitar registros duplicados por id_venta.
- Estado: IMPLEMENTADO_LOCALMENTE. Validación final en la cuenta pendiente.

### DEC-015: Carga parcial y control de recargas

- Utilizar COPY INTO con ON_ERROR = CONTINUE.
- Registrar el archivo de origen con METADATA$FILENAME.
- Registrar el momento de escaneo con
  METADATA$START_SCAN_TIME.
- Conservar los siete registros validos de ventas_1.csv.
- Recuperar la venta 7 desde ventas_2.csv.
- Snowflake evita recargar archivos previamente cargados.
- No utilizar FORCE = TRUE en las cargas normales.
- Implementar MERGE para controlar duplicados por id_venta.
- Estado: carga inicial realizada.

### DEC-016: Control de duplicados en ventas

- Utilizar MERGE directamente desde STG_VENTAS.
- No utilizar tablas temporales ni auxiliares.
- Comparar registros mediante id_venta.
- Insertar exclusivamente registros inexistentes.
- No actualizar registros previamente cargados.
- Conservar los metadatos de la primera ingesta.
- Interpretar fechas mediante formatos explicitos.
- Validar las fechas antes de ejecutar MERGE.
- Separar implementacion y verificaciones.
- Estado: pendiente de verificacion.

### DEC-017: Recuperacion de precios historicos

- Recuperar los precios faltantes desde RAW.VENTAS.
- No escribir precios manualmente.
- Utilizar GROUP BY para obtener un precio por producto.
- No utilizar DISTINCT como unica garantia de unicidad.
- Rechazar precios nulos, negativos o inconsistentes.
- Validar las coincidencias mediante LEFT JOIN.
- Utilizar INNER JOIN durante la carga.
- Utilizar MERGE para evitar duplicados existentes.
- No crear tablas temporales ni auxiliares.
- Conservar los archivos originales.
- Estado: pendiente de verificacion.

### DEC-018: Idempotencia de cargas

- Reutilizar el MERGE existente para reprocesar ventas_3.csv.
- Comparar registros mediante id_venta.
- Insertar exclusivamente registros inexistentes.
- Conservar los valores y metadatos originales.
- Verificar el conteo total y los identificadores unicos.
- Comparar el estado anterior y posterior a la recarga.
- No utilizar COPY INTO para esta prueba.
- No crear tablas auxiliares.
- Estado: pendiente de verificacion.

### DEC-019: Carga inicial de clientes

- Utilizar COPY INTO para cargar clientes.csv.
- Leer los datos desde STG_CLIENTES.
- Utilizar FF_CSV.
- Utilizar ON_ERROR = ABORT_STATEMENT.
- Evitar cargas parciales ante errores.
- Conservar los valores originales del negocio.
- Completar los metadatos de trazabilidad.
- No crear tablas temporales ni auxiliares.
- Verificar cantidad, unicidad y ausencia de nulos.
- Estado: pendiente de verificacion.

## Parte 3: JSON y carga continua

### DEC-020

- Usar JSON por línea sin modificar los valores de origen. Conservar documento,
  archivo, número de fila del archivo y momento de ingesta en RAW.
- Separar carga inicial y continua con stages propios. Usar REFRESH para la
  demostración manual o eventos internos si la vista previa está disponible en AWS.
- Estado: IMPLEMENTADO_LOCALMENTE. Ingesta y proveedor PENDIENTE_VERIFICACION.

## Parte 4: Procesamiento incremental

### DEC-021

- Un archivo publicado conserva nombre y contenido. La primera copia de cada
  fila de archivo determina su antigüedad. Gana la versión cargada más reciente.
- Procesar ambos destinos con una sola foto del lote y una transacción.
- El stream de inserciones incluye las filas iniciales y la tarea corre cada
  cinco minutos. La tabla dinámica tiene un objetivo de cinco minutos.
- Estado: IMPLEMENTADO_LOCALMENTE. Pipeline PENDIENTE_EJECUCION.

## Parte 5: Rendimiento y costos

### DEC-022

- Usar un histórico sintético reproducible y controlar las condiciones de caché.
- Volver a XSMALL al terminar. Basar las recomendaciones en historial y perfil.
- Estado: IMPLEMENTADO_LOCALMENTE. Tiempos y costos PENDIENTE_EJECUCION.

## Parte 6: Seguridad y control de acceso

### DEC-023

- Administrar grants con SECURITYADMIN. Las políticas se vinculan por el
  propietario autorizado. Las vistas seguras publican la alternativa para Standard.
- La ciudad en la fila determina el acceso de R_ANALISIS. SYSADMIN conserva
  acceso a filas para que continúen la tarea y los refrescos bajo su rol.
- Estado: IMPLEMENTADO_LOCALMENTE. Edición y accesos PENDIENTE_VERIFICACION.

## Parte 7: Agentes

### DEC-024

- Mantener Python y el modelo Gemini configurado. Limitar la aplicación a
  lectura de contexto autorizado y propuestas de texto. Validar el plan del
  coordinador antes de despachar especialistas.
- La conexión a una fuente ficticia de solo lectura queda para una fase posterior.
- Estado: IMPLEMENTADO_LOCALMENTE. Nuevas pruebas con Gemini PENDIENTE_EJECUCION.
