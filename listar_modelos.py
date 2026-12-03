"""Consulta explícita de los modelos disponibles en la conexión Gemini existente."""

from google.genai import errors
from httpx2 import RequestError

from src.llm import ErrorAgente, crear_cliente


def main():
    try:
        cliente, _ = crear_cliente()
        with cliente:
            for modelo in cliente.models.list():
                if "generateContent" in (modelo.supported_actions or []):
                    print(modelo.name)
    except ErrorAgente as error:
        print(error)
    except (errors.APIError, RequestError, TimeoutError):
        print("No se pudo consultar el catálogo de Gemini.")


if __name__ == "__main__":
    main()
