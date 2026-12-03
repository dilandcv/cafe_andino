"""Acceso a Gemini. Las credenciales se leen al realizar una solicitud."""

import os
from pathlib import Path

from dotenv import load_dotenv
from google import genai
from google.genai import errors, types
from httpx2 import RequestError


class ErrorAgente(Exception):
    """Error de la aplicación con un mensaje apto para la terminal."""


class ErrorRespuesta(ErrorAgente):
    """Gemini no devolvió una respuesta en el formato esperado."""


def crear_cliente():
    load_dotenv(Path(__file__).resolve().parent.parent / ".env")
    api_key = os.getenv("GEMINI_API_KEY", "").strip()
    modelo = os.getenv("GEMINI_MODEL", "").strip()
    if not api_key or not modelo:
        raise ErrorAgente("Define GEMINI_API_KEY y GEMINI_MODEL en el entorno o en .env.")

    cliente = genai.Client(
        api_key=api_key, vertexai=False, http_options=types.HTTPOptions(timeout=30_000)
    )
    return cliente, modelo


def generar_respuesta(pregunta, instrucciones, esquema=None):
    opciones = {"system_instruction": instrucciones}
    if esquema is not None:
        opciones["response_mime_type"] = "application/json"
        opciones["response_json_schema"] = esquema

    try:
        cliente, modelo = crear_cliente()
        with cliente:
            respuesta = cliente.models.generate_content(
                model=modelo,
                contents=pregunta,
                config=types.GenerateContentConfig(**opciones),
            )
            texto = respuesta.text
    except errors.APIError as error:
        raise ErrorAgente(f"Gemini devolvió un error de API (código {error.code}).") from None
    except (RequestError, TimeoutError):
        raise ErrorAgente("No se pudo completar la solicitud a Gemini. Revisa la conexión.") from None
    except (AttributeError, TypeError, ValueError):
        raise ErrorRespuesta("Gemini devolvió una respuesta inválida.") from None

    if not isinstance(texto, str) or not texto.strip():
        raise ErrorRespuesta("Gemini devolvió una respuesta vacía.")
    return texto.strip()
