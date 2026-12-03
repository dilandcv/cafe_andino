# Reporte final de implementación de Café Andino

Fecha de revisión local: 2026-12-03.

## Auditoría y correcciones

El repositorio en `edf3b63` ya incluía el entorno de Snowflake reportado como verificado, la carga parcial de ventas 1, el MERGE de ventas 2 y el contexto de los agentes. El menú solo ofrecía SQL y calidad. Los cinco archivos de agentes ya existían como fichas. Faltaban las cargas de ventas 3 y de clientes en el SQL, las partes 3 a 6, la orquestación de agentes en Python, una suite local y la guía operativa.

Se movieron las consultas de verificación al archivo central, se completaron cargas y verificaciones de lotes y se corrigió la selección de candidatos duplicados dentro de un lote. Se restauró un salto de línea entre dos registros históricos de bitácora y se preservó el contenido de los 18 registros. Los CSV originales permanecen idénticos a Git. Se convirtió `requirements.txt` a UTF-8 y se conservaron las dependencias directas de la aplicación y de pytest. Gemini se inicializa al consultar un agente y los mensajes de error omiten el contenido devuelto por el proveedor.

## Entregables y decisiones

| Parte | Entrega local | Estado de ejecución o evidencia |
| --- | --- | --- |
| 1. Entorno | Script de creación de objetos ausentes y verificación separada | VERIFICADO previamente según la bitácora. El estado actual se comprueba con V1. |
| 2. Lotes | Recuperación de precios históricos, MERGE idempotente, carga de clientes con metadatos y controles de calidad | PENDIENTE_VERIFICACION. Se esperan 15 ventas únicas y 5 clientes únicos. |
| 3. Pedidos | JSON por línea, VARIANT con trazabilidad, detalle y pedidos vacíos, pipe y dos stages internos | PENDIENTE_EJECUCION. Se usaron los datos de la solicitud porque no se encontró el documento original. El modo predeterminado es la demostración con REFRESH. |
| 4. Incremental | Stream de inserciones, arranque desde filas iniciales, tarea transaccional, tabla dinámica y bloques de suspensión | PENDIENTE_EJECUCION. Una tabla temporal limitada a la llamada fija una sola versión del lote para ambos destinos. |
| 5. Rendimiento | Histórico de cinco millones de filas, escenarios de caché, cambios aprobados de tamaño, clustering, métricas y plantillas | PENDIENTE_EJECUCION. Tiempos, créditos y efectos del clustering requieren mediciones. |
| 6. Seguridad | Roles, grants, máscara, acceso por filas, vistas seguras para Standard y 18 pruebas de acceso | PENDIENTE_VERIFICACION. Depende de edición, roles efectivos y aprobación. |
| 7. Agentes | Menú y fichas de los cinco agentes, coordinador, adjuntos de calidad y validaciones | IMPLEMENTADO_LOCALMENTE. Pruebas unitarias VERIFICADO. Casos nuevos con Gemini PENDIENTE_EJECUCION. |
| Fase posterior | Lectura de fuente ficticia y prueba de escritura denegada | BLOQUEADO por alcance de esta fase. |

Los ocho documentos, las nueve líneas vigentes, el pedido sin ítems y la cantidad 4 del pedido 102 son resultados esperados a partir de los archivos locales. Falta comprobarlos en la cuenta junto con el pedido 107 y el refresco de `RESUMEN_DIARIO`. El número de fila en el archivo facilita resolver reenvíos. Una corrección publicada usa un archivo nuevo y conserva cada documento original en RAW.

La disponibilidad de eventos para un stage interno depende de que la cuenta esté alojada en AWS y admita la vista previa. Las políticas de columna y fila requieren Enterprise o superior. En Standard se publica por vistas seguras sin acceso directo de análisis a las tablas protegidas. La guía especifica las comprobaciones y quién aprueba los cambios. [CREATE PIPE](https://docs.snowflake.com/en/sql-reference/sql/create-pipe) · [Masking Policy](https://docs.snowflake.com/en/sql-reference/sql/create-masking-policy) · [Row Access Policy](https://docs.snowflake.com/en/sql-reference/sql/create-row-access-policy)

## Resultados reales de la revisión local

- `.venv/bin/python -m pytest -q` — 42 pruebas aprobadas. Incluyen prompts, rutas, datos de origen, despacho, minimización por tarea, respuestas inválidas, restricciones técnicas y delegación simulada.
- `.venv/bin/python -m pip check` — sin dependencias rotas.
- La terminal abrió el menú, gestionó una opción y una pregunta inválidas y salió sin invocar un proveedor.
- `git diff --check` — sin errores de espacios. Comparación de los cuatro CSV de origen con HEAD — sin cambios.
- La sintaxis y las capacidades de Snowflake se revisaron contra documentación oficial. La validación en el motor, las mediciones y las respuestas reales de los nuevos agentes quedan pendientes. El filtro de salida de calidad comprueba patrones comunes y las reglas semánticas requieren revisar la salida real.

No se ejecutó SQL ni se realizaron llamadas a Snowflake o Gemini durante la implementación. Tampoco se realizaron commits o push. El archivo privado `.env` no se editó.

## Orden para ejecutar

1. `verificaciones.sql` V1 y `01_entorno.sql` solo para objetos ausentes.
2. `02_cargas_por_lotes.sql` 2.2–2.10 según estado, intercalando V2.1–V2.10. Cierra la verificación de clientes antes de usar pedidos.
3. `03_pedidos_json.sql` 3.1 → 3.2 → 3.3A → 3.3B → 3.4A → 3.4B para modo manual. Verifica los lotes 1 y 2 al cargar.
4. `04_procesamiento_incremental.sql` 4.1 → 4.1B → 4.2A → 4.2B si falta el grant → 4.2C → 4.3 → 4.4 en modo manual. Tras verificar el lote 3 y el refresco, ejecuta 4.5A y 4.5B.
5. `05_rendimiento_costos.sql` 5.1 → 5.2 → 5.3 → 5.4 → 5.5A, ejecutando cada medición y anotando su Query ID antes de avanzar.
6. `06_seguridad.sql` 6.1 → 6.2 → 6.4 y 6.5 en Enterprise, o 6.6 en Standard. Ejecuta después las 18 pruebas de 6.3 y V6.3. Termina con 5.5B y 5.5C si los warehouses siguen activos.

La [guía de ejecución](guia_ejecucion_snowflake.md) indica las subidas por etapa, las sentencias que deben compartir sesión, las comprobaciones y las restricciones de cada cuenta.

## Conexiones aplazadas

La integración existente con Gemini genera texto a partir de datos y contexto local autorizado. La demostración de la fuente ficticia de solo lectura, los conectores y credenciales de Snowflake, MCP, las herramientas de ejecución y las integraciones adicionales quedan fuera de esta fase.

## Archivos creados (22)

- `datos/pedidos_1.json`
- `datos/pedidos_2.json`
- `datos/pedidos_3.json`
- `documentacion/auditoria_proyecto.md`
- `documentacion/guia_ejecucion_snowflake.md`
- `documentacion/parte_02_cargas_por_lotes.md`
- `documentacion/parte_03_pedidos_json.md`
- `documentacion/parte_04_procesamiento_incremental.md`
- `documentacion/parte_05_rendimiento_costos.md`
- `documentacion/parte_06_seguridad.md`
- `documentacion/parte_07_agentizacion.md`
- `documentacion/pruebas_agente_coordinador.md`
- `documentacion/pruebas_agente_rendimiento.md`
- `documentacion/pruebas_agente_seguridad.md`
- `documentacion/reporte_final_implementacion.md`
- `snowflake/03_pedidos_json.sql`
- `snowflake/04_procesamiento_incremental.sql`
- `snowflake/05_rendimiento_costos.sql`
- `snowflake/06_seguridad.sql`
- `src/coordinador.py`
- `tests/test_agentes.py`
- `tests/test_datos_y_configuracion.py`

## Archivos modificados (27)

- `.env.example`
- `.gitignore`
- `AGENTS.md`
- `README.md`
- `agentes/agente_calidad.md`
- `agentes/agente_coordinador.md`
- `agentes/agente_rendimiento.md`
- `agentes/agente_seguridad.md`
- `agentes/agente_sql.md`
- `contexto/decisiones.md`
- `contexto/estructura_snowflake.md`
- `contexto/glosario.md`
- `contexto/negocio.md`
- `documentacion/autonomia.md`
- `documentacion/bitacora.csv`
- `documentacion/matriz_tareas.csv`
- `documentacion/parte_01_entorno.md`
- `documentacion/pruebas_agente_calidad.md`
- `documentacion/pruebas_agente_sql.md`
- `listar_modelos.py`
- `main.py`
- `requirements.txt`
- `snowflake/01_entorno.sql`
- `snowflake/02_cargas_por_lotes.sql`
- `snowflake/verificaciones.sql`
- `src/agente_base.py`
- `src/llm.py`

## Árbol final del proyecto

```text
cafe_andino/
├── agentes/
│   ├── agente_calidad.md
│   ├── agente_coordinador.md
│   ├── agente_rendimiento.md
│   ├── agente_seguridad.md
│   └── agente_sql.md
├── contexto/
│   ├── decisiones.md
│   ├── estructura_snowflake.md
│   ├── glosario.md
│   └── negocio.md
├── datos/
│   ├── clientes.csv
│   ├── pedidos_1.json
│   ├── pedidos_2.json
│   ├── pedidos_3.json
│   ├── ventas_1.csv
│   ├── ventas_2.csv
│   └── ventas_3.csv
├── documentacion/
│   ├── auditoria_proyecto.md
│   ├── autonomia.md
│   ├── bitacora.csv
│   ├── guia_ejecucion_snowflake.md
│   ├── matriz_tareas.csv
│   ├── parte_01_entorno.md
│   ├── parte_02_cargas_por_lotes.md
│   ├── parte_03_pedidos_json.md
│   ├── parte_04_procesamiento_incremental.md
│   ├── parte_05_rendimiento_costos.md
│   ├── parte_06_seguridad.md
│   ├── parte_07_agentizacion.md
│   ├── pruebas_agente_calidad.md
│   ├── pruebas_agente_coordinador.md
│   ├── pruebas_agente_rendimiento.md
│   ├── pruebas_agente_seguridad.md
│   ├── pruebas_agente_sql.md
│   └── reporte_final_implementacion.md
├── snowflake/
│   ├── 01_entorno.sql
│   ├── 02_cargas_por_lotes.sql
│   ├── 03_pedidos_json.sql
│   ├── 04_procesamiento_incremental.sql
│   ├── 05_rendimiento_costos.sql
│   ├── 06_seguridad.sql
│   └── verificaciones.sql
├── src/
│   ├── agente_base.py
│   ├── bitacora.py
│   ├── coordinador.py
│   └── llm.py
├── tests/
│   ├── test_agentes.py
│   └── test_datos_y_configuracion.py
├── .env.example
├── .gitignore
├── AGENTS.md
├── README.md
├── listar_modelos.py
├── main.py
└── requirements.txt
```
