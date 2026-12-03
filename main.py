"""Menú de terminal de Café Andino."""

from src.agente_base import COORDINADOR, ESPECIALISTAS, ejecutar_agente
from src.llm import ErrorAgente


OPCIONES = dict(zip(
    ("1", "2", "3", "4", "5"),
    (*ESPECIALISTAS, COORDINADOR),
))


def main():
    print("=== Sistema multiagente Café Andino ===")
    while True:
        print("\n1. SQL\n2. Calidad\n3. Seguridad\n4. Rendimiento\n5. Coordinador\n0. Salir")
        try:
            opcion = input("\nSelecciona una opción: ").strip()
            if opcion == "0":
                return
            if opcion not in OPCIONES:
                print("Opción no válida.")
                continue

            pregunta = input("Escribe tu pregunta: ").strip()
            if not pregunta:
                print("Escribe una pregunta para continuar.")
                continue

            agente = OPCIONES[opcion]
            archivo = None
            if agente == "agente_calidad":
                archivo = input("CSV o JSON de datos/ (Enter para omitir): ").strip()
            respuesta = ejecutar_agente(agente, pregunta, archivo)
            print(f"\nRespuesta de {agente}\n{respuesta}")
        except ErrorAgente as error:
            print(f"\n{error}")
        except (OSError, UnicodeError):
            print("\nNo se pudo leer un archivo local del proyecto.")
        except (EOFError, KeyboardInterrupt):
            print()
            return


if __name__ == "__main__":
    main()
