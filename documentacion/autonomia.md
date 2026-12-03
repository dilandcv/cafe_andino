# Autonomía de los agentes de Café Andino

| Agente | Puede hacer durante la interacción | Propuestas que requieren decisión humana | Acciones prohibidas |
| --- | --- | --- | --- |
| SQL | Explicar y revisar SQL. Redactar consultas sobre estructuras documentadas. | Cambios de objetos, transformaciones y escrituras. | Ejecutar SQL, modificar datos, obtener credenciales o inventar estructuras. |
| Calidad | Examinar datos proporcionados o los CSV y JSON autorizados. Explicar evidencia de anomalías. | Correcciones de datos, deduplicación y nuevas reglas de validación. | Generar SQL, ejecutar consultas, modificar fuentes o inferir reglas y fechas. |
| Seguridad | Diagnosticar privilegios, políticas y accesos descritos. | Concesiones, revocaciones, cambios de roles y políticas. | Aplicar cambios o acceder a datos, cuentas y credenciales. |
| Rendimiento | Interpretar perfiles, historial, costos y tamaños informados. | Cambios de tamaño, clustering, consultas de producción y automatización. | Cambiar configuraciones, ejecutar pruebas remotas o inventar métricas. |
| Coordinador | Planificar, llamar a especialistas registrados y sintetizar sus respuestas. | Derivar propuestas críticas para revisión humana. | Delegar una operación remota o aprobársela a sí mismo. |

Siempre requiere aprobación humana aplicar un grant, revocarlo, anexar o quitar una política, eliminar datos, cambiar un warehouse, cambiar una tabla, activar o modificar una tarea, definir clustering o cambiar una regla de transformación. La persona autorizada ejecuta y verifica la acción.

## Controles comprobables en Python

El proveedor solo recibe contexto y una solicitud para generar texto. La aplicación no ofrece herramientas al modelo, credenciales de Snowflake, conectores ni un intérprete SQL. El lector abre en modo lectura un conjunto fijo de rutas y rechaza aliases y enlaces simbólicos. El menú limita las opciones y el coordinador valida nombres, unicidad y campos del plan antes de llamar a especialistas. Calidad rechaza bloques de código y patrones comunes de SQL en la salida. pytest verifica estas barreras con llamadas simuladas.

## Reglas que dependen del modelo

Los prompts indican cómo usar la evidencia, qué propuestas exigen aprobación, qué texto se debe rechazar y qué información omitir al delegar. El filtro textual de calidad detecta patrones comunes. La aplicación no puede certificar que una respuesta en lenguaje natural esté completa, conserve mínimos detalles o carezca de afirmaciones inventadas. Las pruebas con Gemini y las verificaciones de una persona siguen pendientes.

La futura fuente ficticia de solo lectura exige una fase propia. Queda pendiente demostrar lectura y un intento de escritura denegado. Esta fase conserva únicamente lectura de contexto y archivos locales autorizados.
