from src.agente_base import ejecutar_agente
from google.genai import errors

print("=== SISTEMA MULTIAGENTE CAFE ANDINO ===")

print("\nAgentes disponibles:")
print("1. Agente SQL")
print("2. Agente de calidad")

opcion = input("\nSelecciona un agente: ")

if opcion == "1":
    nombre_agente = "agente_sql"

elif opcion == "2":
    nombre_agente = "agente_calidad"

else:
    print("Opcion no valida")
    exit()

pregunta = input("\nEscribe tu pregunta: ")

try:
    respuesta = ejecutar_agente(
        nombre_agente,
        pregunta
    )

    print(f"\nRespuesta de {nombre_agente}:")
    print(respuesta)

except errors.APIError as error:
    print("\nError de la API:")
    print(f"Codigo: {error.code}")
    print(f"Mensaje: {error.message}")