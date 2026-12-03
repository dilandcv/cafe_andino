# Café Andino

Proyecto integrador de Snowflake y Python. Tres tiendas físicas envían ventas en CSV y la tienda online envía pedidos en JSON. La base `CAFE_ANDINO` usa `RAW` para ingesta, `STAGING` para transformación y `ANALYTICS` para reportes. Los agentes generan análisis y propuestas con Gemini.

## Ejecutar en Snowflake

Sigue la [guía manual de Snowsight](documentacion/guia_ejecucion_snowflake.md). Los seis scripts numerados están en [snowflake](snowflake) y las consultas de control en [verificaciones.sql](snowflake/verificaciones.sql). Empieza verificando los objetos existentes de la parte 1 y la carga de clientes de la parte 2. La guía indica cuándo subir archivos, lanzar cargas, revisar resultados, pedir aprobación y suspender las automatizaciones.

## Ejecutar los agentes

Usa Python 3.12. En Linux o macOS:

```bash
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/python main.py
.venv/bin/python -m pytest -q
```

En Windows con PowerShell:

```powershell
py -3.12 -m venv .venv
.venv\Scripts\python.exe -m pip install -r requirements.txt
.venv\Scripts\python.exe main.py
.venv\Scripts\python.exe -m pytest -q
```

Antes de consultar un agente, define `GEMINI_API_KEY` y `GEMINI_MODEL` en el entorno o en tu archivo local `.env`. Para una instalación nueva usa [.env.example](.env.example) y guarda la clave de forma privada. El modelo configurado para el proyecto es `gemini-3.5-flash-lite`. El menú ofrece SQL, calidad, seguridad, rendimiento y coordinación. La opción de calidad permite adjuntar los CSV o JSON de [datos](datos) por nombre.

pytest usa un proveedor simulado. Las pruebas reales de Gemini y las verificaciones de Snowflake se registran por separado. La [autonomía de los agentes](documentacion/autonomia.md) describe qué puede hacer la aplicación y qué debe ejecutar una persona.

## Seguimiento

- [Auditoría inicial](documentacion/auditoria_proyecto.md)
- [Matriz de tareas](documentacion/matriz_tareas.csv)
- [Bitácora](documentacion/bitacora.csv)
- [Reporte de implementación](documentacion/reporte_final_implementacion.md)
