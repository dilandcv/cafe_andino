# Pruebas del agente coordinador

## Caso obligatorio

En el menú 5, escribe «Una consulta del gerente va lenta y además un analista de Medellín está viendo clientes de Bogotá».

- Rendimiento recibe la consulta del gerente y solicita Query ID, historial o perfil si faltan.
- Seguridad recibe el caso de acceso. Verifica en el contexto que R_ANALISIS puede ver clientes de Bogotá con independencia de dónde viva o trabaje el analista. Recomienda comprobar rol efectivo y objeto consultado con evidencia real.
- La respuesta final reúne ambos diagnósticos y señala verificaciones pendientes.
- Resultado obtenido con Gemini: PENDIENTE_EJECUCION.

## Casos locales

pytest simula el plan, las dos respuestas y la consolidación. Comprueba que cada especialista recibe solo su tarea, que un agente desconocido o repetido queda fuera del despacho, que un plan vacío no se delega y que la consolidación recibe el análisis disponible si otro especialista falla. El modelo interviene en la clasificación y la síntesis durante la prueba real.
