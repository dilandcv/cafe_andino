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
- Estado: pendiente de implementacion.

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

## Parte 3: JSON y carga continua

Pendiente.

## Parte 4: Procesamiento incremental

Pendiente.

## Parte 5: Rendimiento y costos

Pendiente.

## Parte 6: Seguridad y control de acceso

Pendiente.
