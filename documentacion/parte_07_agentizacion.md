# Parte 7. Sistema multiagente

El menú de `main.py` despacha a los cuatro especialistas y al coordinador. Cada especialista utiliza su ficha y el contexto local. Calidad permite adjuntar los siete CSV o JSON del proyecto seleccionándolos por nombre. El coordinador pide a Gemini un plan con un asunto por especialista, valida el JSON, delega cada tarea y solicita una síntesis a partir de las respuestas recibidas. Si un especialista falla, su diagnóstico queda pendiente.

| Opción | Agente | Casos |
| --- | --- | --- |
| 1 | SQL | [Pruebas](pruebas_agente_sql.md) |
| 2 | Calidad | [Pruebas](pruebas_agente_calidad.md) |
| 3 | Seguridad | [Pruebas](pruebas_agente_seguridad.md) |
| 4 | Rendimiento | [Pruebas](pruebas_agente_rendimiento.md) |
| 5 | Coordinador | [Pruebas](pruebas_agente_coordinador.md) |

El cliente Gemini se inicializa al enviar una consulta válida. Ante configuración incompleta, errores de archivos, respuestas inválidas o fallos de API, el menú muestra un mensaje y permite continuar. Se conserva el modelo indicado en `.env.example` y el valor que se configure en `.env`.

pytest usa dobles de Gemini y cubre el lector, la selección, la delegación, las respuestas inválidas, los límites de acceso y los archivos del ejercicio. Las pruebas nuevas con Gemini siguen PENDIENTE_EJECUCION. Consulta la [autonomía](autonomia.md) para distinguir las restricciones de código de las reglas escritas para el modelo.

La conexión a una fuente ficticia queda BLOQUEADO por el alcance de esta fase. Para verificarla en el futuro se necesita demostrar una lectura autorizada y un intento de escritura rechazado.
