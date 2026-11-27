from src.agente_base import ejecutar_agente
from google.genai import errors

print("=== SISTEMA MULTIAGENTE CAFE ANDINO ===")
print("Agente activo: SQL")

pregunta = input("\nEscribe tu pregunta: ")

try:
    respuesta = ejecutar_agente(
        "agente_sql",
        pregunta
    )

    print("\nRespuesta del agente SQL:")
    print(respuesta)

except errors.APIError as error:
    print("\nError de la API:")
    print(f"Codigo: {error.code}")
    print(f"Mensaje: {error.message}")