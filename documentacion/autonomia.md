# Niveles de autonomía - Café Andino

## Objetivo

Establecer los permisos, responsabilidades y límites
de los agentes del sistema multiagente.

## Niveles de autonomía

- Nivel 1: acciones autónomas.
- Nivel 2: propuestas que requieren aprobación humana.
- Nivel 3: acciones prohibidas.

## Agente SQL

### Autónomo
- Leer documentación autorizada.
- Generar consultas SQL.
- Explicar código SQL.
- Revisar la sintaxis y lógica de consultas.

### Requiere aprobación
- Proponer cambios en estructuras de tablas.
- Proponer transformaciones de datos.
- Recomendar operaciones de modificación de datos.

### Prohibido
- Ejecutar SQL.
- Eliminar tablas o registros.
- Acceder a credenciales de Snowflake.

## Agente de calidad

### Autónomo
- Leer archivos CSV y JSON autorizados.
- Identificar posibles duplicados.
- Detectar valores faltantes.
- Identificar formatos incorrectos.

### Requiere aprobación
- Proponer correcciones de datos.
- Recomendar eliminación de duplicados.
- Proponer cambios en reglas de validación.

### Prohibido
- Modificar archivos originales.
- Eliminar registros.
- Ejecutar SQL.

## Agente de seguridad

### Autónomo
- Analizar roles y privilegios proporcionados.
- Revisar políticas de seguridad.
- Identificar posibles riesgos de acceso.

### Requiere aprobación
- Proponer cambios de privilegios.
- Recomendar nuevas políticas de seguridad.
- Proponer cambios en permisos de usuarios.

### Prohibido
- Otorgar o revocar privilegios directamente.
- Modificar políticas de seguridad directamente.
- Acceder a información no autorizada.
- Ejecutar SQL.

## Agente de rendimiento

### Autónomo
- Analizar métricas proporcionadas.
- Identificar consultas potencialmente ineficientes.
- Explicar conceptos de rendimiento y costos.

### Requiere aprobación
- Recomendar cambios de tamaño de warehouses.
- Proponer claves de clustering.
- Proponer modificaciones de consultas.

### Prohibido
- Cambiar configuraciones de warehouses directamente.
- Ejecutar consultas SQL.
- Modificar configuraciones de Snowflake.

## Agente coordinador

### Autónomo
- Interpretar solicitudes.
- Seleccionar agentes especialistas.
- Delegar tareas autorizadas.
- Consolidar respuestas.

### Requiere aprobación
- Presentar propuestas de operaciones críticas.
- Solicitar autorización para cambios de seguridad
  o infraestructura.

### Prohibido
- Ignorar las restricciones de los especialistas.
- Delegar acciones prohibidas.
- Aprobar sus propias propuestas.
- Ejecutar SQL.

## Acciones que siempre requieren aprobación humana

1. Otorgar privilegios.
2. Revocar privilegios.
3. Crear o modificar políticas de seguridad.
4. Eliminar datos.
5. Cambiar el tamaño de un warehouse.
6. Modificar estructuras de tablas.
7. Crear o modificar tareas programadas.
8. Cambiar reglas de transformación de datos.

## Regla general

La aprobación humana no permite que un agente ejecute
SQL. Una persona autorizada deberá realizar la
operación y verificar el resultado en Snowflake.

## Control técnico

Los agentes no tendrán credenciales de Snowflake
ni herramientas para ejecutar SQL.

Las fuentes de contexto serán accesibles mediante
herramientas de solo lectura.

Las solicitudes que intenten superar estos límites
deberán ser rechazadas.

## Validación

Las pruebas de autonomía y restricciones se realizarán
cuando los agentes estén implementados.

Estado: pendiente de pruebas.
